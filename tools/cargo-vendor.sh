#!/usr/bin/env bash
# Write the vendored crates of a Rust source as a source archive, for a
# recipe's sources.sh: `cargo vendor --locked --versioned-dirs` of the
# crates its Cargo.lock names, packed reproducibly like cps-vendor.tar.gz
# (tools/cps.sh). The archive holds vendor/CRATE-VERSION/ and
# cargo-home/config.toml, which points cargo at
# /build/blfs-support/rust-tools-vendor/vendor.
#
# usage: tools/cargo-vendor.sh RECIPE_DIR DIR OUTPUT SOURCE [LOCKFILE]
#
# SOURCE is the recipe's crate archive and LOCKFILE an optional Cargo.lock
# source that replaces the archive's. Each is taken from DIR, the recipe
# directory, or .cache/distfiles, or else downloaded from the recipe's URL.
# OUTPUT ends in .tar.gz or .tar.zst and gets the recipe's epoch as the
# time of every member. Nothing is written when DIR already has OUTPUT.
# Downloaded crates are kept in .cache/cargo-home; Cargo.lock pins them.
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname -- "$0")/lib.sh"
(($# == 4 || $# == 5)) || die 'usage: tools/cargo-vendor.sh RECIPE_DIR DIR OUTPUT SOURCE [LOCKFILE]'
recipe_dir=$1 dir=$2 output=$3 source=$4 lockfile=${5:-}
recipe=$recipe_dir/build.kdl
[[ -f $dir/$output ]] && exit 0
case $output in
    *.tar.gz | *.tar.zst) ;;
    *) die "$output: the archive must end in .tar.gz or .tar.zst" ;;
esac
epoch=$(sed -n -E 's/^build architecture="[^"]*" epoch=([0-9]+).*/\1/p' "$recipe")
[[ -n $epoch ]] || die "$recipe: no epoch"
umask 022
mkdir -p -- "$cache/tmp"
work=$(mktemp -d "$cache/tmp/cargo-vendor.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT

# Print the path of source NAME: from DIR, the recipe directory, the
# distfiles cache, or a download of the recipe's first URL for it.
fetch() {
    local name=$1 candidate url
    for candidate in "$dir/$name" "$recipe_dir/$name" "$cache/distfiles/$name"; do
        if [[ -f $candidate ]]; then
            printf '%s\n' "$candidate"
            return
        fi
    done
    url=$(awk -v name="$name" '
        $0 ~ "^    source \"" name "\".* \\{$" { inside = 1; next }
        inside && /^    \}$/ { exit }
        inside && /^        url "[^"]*"$/ { split($0, field, "\""); print field[2]; exit }
    ' "$recipe")
    [[ -n $url ]] || die "$recipe: source $name has no URL"
    note "downloading $url" >&2
    curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' \
        --max-redirs 10 -o "$work/$name" -- "$url"
    printf '%s\n' "$work/$name"
}

archive=$(fetch "$source")
mkdir -- "$work/src" "$work/out"
tar -xf "$archive" -C "$work/src"
shopt -s nullglob
roots=("$work"/src/*/)
shopt -u nullglob
((${#roots[@]} == 1)) || die "$source: expected one top-level directory"
root=${roots[0]}
if [[ -n $lockfile ]]; then
    cp -- "$(fetch "$lockfile")" "$root/Cargo.lock"
fi
[[ -f $root/Cargo.lock ]] || die "$source has no Cargo.lock; give one as LOCKFILE"
(
    cd -- "$root"
    CARGO_HOME=$cache/cargo-home cargo vendor --quiet --locked --versioned-dirs "$work/out/vendor" >/dev/null
)
mkdir -- "$work/out/cargo-home"
cat > "$work/out/cargo-home/config.toml" <<'CONFIG'
[source.crates-io]
replace-with = "vendored-sources"

[source.vendored-sources]
directory = "/build/blfs-support/rust-tools-vendor/vendor"

[net]
offline = true
CONFIG
tar --sort=name --format=gnu --mtime="@$epoch" --owner=0 --group=0 --numeric-owner \
    -C "$work/out" -cf "$work/vendor.tar" vendor cargo-home
case $output in
    *.tar.gz) gzip -n -9 < "$work/vendor.tar" > "$work/$output" ;;
    *.tar.zst) zstd -q -19 --no-progress -o "$work/$output" "$work/vendor.tar" ;;
esac
mkdir -p -- "$dir"
mv -- "$work/$output" "$dir/$output"
note "wrote $dir/$output (epoch $epoch)" >&2

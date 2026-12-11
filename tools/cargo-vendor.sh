#!/usr/bin/env bash
# Write the vendored crates of a Rust source as a source archive, for a
# recipe's sources.sh: `cargo vendor --locked --versioned-dirs` of the
# crates its Cargo.lock names, packed reproducibly like cps-vendor.tar.gz
# (tools/cps.sh). The archive holds vendor/CRATE-VERSION/ and
# cargo-home/config.toml, which points cargo at
# /build/blfs-support/rust-tools-vendor/vendor, for crates.io and for each
# git dependency in Cargo.lock.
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

archive=$(recipe_source "$recipe_dir" "$dir" "$source" "$work")
mkdir -- "$work/src" "$work/out"
tar -xf "$archive" -C "$work/src"
shopt -s nullglob
roots=("$work"/src/*/)
shopt -u nullglob
((${#roots[@]} == 1)) || die "$source: expected one top-level directory"
root=${roots[0]}
if [[ -n $lockfile ]]; then
    cp -- "$(recipe_source "$recipe_dir" "$dir" "$lockfile" "$work")" "$root/Cargo.lock"
fi
[[ -f $root/Cargo.lock ]] || die "$source has no Cargo.lock; give one as LOCKFILE"
(
    cd -- "$root"
    # Not --quiet: it also suppresses the source configuration on stdout.
    # The per-crate progress on stderr is shown only when vendoring fails.
    CARGO_HOME=$cache/cargo-home cargo vendor --locked --versioned-dirs "$work/out/vendor" \
        > "$work/vendor-config.toml" 2> "$work/vendor.log" || { cat -- "$work/vendor.log" >&2; exit 1; }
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
# Git dependencies need their own source replacement: keep the stanzas
# cargo vendor prints for them, which name the same vendored directory.
awk '/^\[source\."git\+/ { keep = 1 } /^\[source\.(crates-io|vendored-sources)\]/ { keep = 0 }
    keep && !/^directory/' "$work/vendor-config.toml" >> "$work/out/cargo-home/config.toml"
tar --sort=name --format=gnu --mtime="@$epoch" --owner=0 --group=0 --numeric-owner \
    -C "$work/out" -cf "$work/vendor.tar" vendor cargo-home
case $output in
    *.tar.gz) gzip -n -9 < "$work/vendor.tar" > "$work/$output" ;;
    *.tar.zst) zstd -q -19 --no-progress -o "$work/$output" "$work/vendor.tar" ;;
esac
mkdir -p -- "$dir"
mv -- "$work/$output" "$dir/$output"
note "wrote $dir/$output (epoch $epoch)" >&2

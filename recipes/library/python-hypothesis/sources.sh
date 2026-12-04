#!/usr/bin/env bash
# Write hypothesis-6.170.27-vendor.tar.gz into DIR: the crates that
# hypothesis/rust/Cargo.lock names, packed like tools/cargo-vendor.sh packs
# them. That tool vendors the lockfile at the archive's top level, and
# hypothesis keeps its crate in a subdirectory of the repository.
# Run by tools/build.sh and tools/update-pins.sh.
#
# usage: sources.sh DIR
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
# shellcheck source=../../../tools/lib.sh
source "$here/../../../tools/lib.sh"
(($# == 1)) || die 'usage: sources.sh DIR'
dir=$1 release=hypothesis-6.170.27.tar.gz output=hypothesis-6.170.27-vendor.tar.gz
[[ -f $dir/$output ]] && exit 0
epoch=$(sed -n -E 's/^build architecture="[^"]*" epoch=([0-9]+).*/\1/p' "$here/build.kdl")
[[ -n $epoch ]] || die "$here/build.kdl: no epoch"
umask 022
mkdir -p -- "$cache/tmp"
work=$(mktemp -d "$cache/tmp/hypothesis-vendor.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT

mkdir -- "$work/src" "$work/out"
tar -xf "$(recipe_source "$here" "$dir" "$release" "$work")" -C "$work/src" --strip-components=1 \
    --wildcards '*/hypothesis/rust/*'
(
    cd -- "$work/src/hypothesis/rust"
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
gzip -n -9 < "$work/vendor.tar" > "$work/$output"
mkdir -p -- "$dir"
mv -- "$work/$output" "$dir/$output"
note "wrote $dir/$output (epoch $epoch)"

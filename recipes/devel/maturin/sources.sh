#!/bin/sh
# Write maturin-1.16.0-vendor.tar.gz, the crates that maturin's Cargo.lock names, into DIR.
# Run by tools/build.sh and tools/update-pins.sh; see tools/cargo-vendor.sh.
set -eu
exec "$(dirname -- "$0")/../../../tools/cargo-vendor.sh" "$(dirname -- "$0")" "${1:?usage: sources.sh DIR}" \
    maturin-1.16.0-vendor.tar.gz maturin-1.16.0.tar.gz

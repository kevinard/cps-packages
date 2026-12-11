#!/bin/sh
# Write oo7-0.7.3-vendor.tar.gz, the crates that oo7's Cargo.lock names, into DIR.
# Run by tools/build.sh and tools/update-pins.sh; see tools/cargo-vendor.sh.
set -eu
exec "$(dirname -- "$0")/../../../tools/cargo-vendor.sh" "$(dirname -- "$0")" "${1:?usage: sources.sh DIR}" \
    oo7-0.7.3-vendor.tar.gz oo7-0.7.3.tar.gz Cargo.lock

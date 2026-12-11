#!/bin/sh
# Write zram-generator-1.2.1-vendor.tar.gz, the crates that the checked-in Cargo.lock names, into DIR.
# Run by tools/build.sh and tools/update-pins.sh; see tools/cargo-vendor.sh.
set -eu
exec "$(dirname -- "$0")/../../../tools/cargo-vendor.sh" "$(dirname -- "$0")" "${1:?usage: sources.sh DIR}" \
    zram-generator-1.2.1-vendor.tar.gz zram-generator-1.2.1.tar.gz Cargo.lock

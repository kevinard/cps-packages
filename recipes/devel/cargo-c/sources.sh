#!/bin/sh
# Write cargo-c-0.10.28-vendor.tar.gz, the crates that cargo-c's Cargo.lock names, into DIR.
# Run by tools/build.sh and tools/update-pins.sh; see tools/cargo-vendor.sh.
set -eu
exec "$(dirname -- "$0")/../../../tools/cargo-vendor.sh" "$(dirname -- "$0")" "${1:?usage: sources.sh DIR}" \
    cargo-c-0.10.28-vendor.tar.gz cargo-c-0.10.28.tar.gz blfs-cargo-c-0.10.28-Cargo.lock

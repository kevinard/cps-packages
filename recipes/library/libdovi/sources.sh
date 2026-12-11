#!/bin/sh
# Write libdovi-3.4.0-vendor.tar.gz, the crates that dolby_vision's Cargo.lock names, into DIR.
# Run by tools/build.sh and tools/update-pins.sh; see tools/cargo-vendor.sh.
set -eu
exec "$(dirname -- "$0")/../../../tools/cargo-vendor.sh" "$(dirname -- "$0")" "${1:?usage: sources.sh DIR}" \
    libdovi-3.4.0-vendor.tar.gz dolby_vision-3.4.0.crate

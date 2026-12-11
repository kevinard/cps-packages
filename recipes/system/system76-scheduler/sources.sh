#!/bin/sh
# Write system76-scheduler-2.0.2-vendor.tar.gz, the crates that system76-scheduler's Cargo.lock names, into DIR.
# Run by tools/build.sh and tools/update-pins.sh; see tools/cargo-vendor.sh.
set -eu
exec "$(dirname -- "$0")/../../../tools/cargo-vendor.sh" "$(dirname -- "$0")" "${1:?usage: sources.sh DIR}" \
    system76-scheduler-2.0.2-vendor.tar.gz system76-scheduler-2.0.2.tar.gz

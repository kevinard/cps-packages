#!/bin/sh
# Write cbindgen-0.29.4-vendor.tar.gz, the crates that cbindgen's Cargo.lock names, into DIR.
# Run by tools/build.sh and tools/update-pins.sh; see tools/cargo-vendor.sh.
set -eu
exec "$(dirname -- "$0")/../../../tools/cargo-vendor.sh" "$(dirname -- "$0")" "${1:?usage: sources.sh DIR}" \
    cbindgen-0.29.4-vendor.tar.gz cbindgen-0.29.4.tar.gz

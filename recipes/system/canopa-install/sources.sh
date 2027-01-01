#!/bin/sh
# Write canopa-install-64eec61e13-vendor.tar.gz, the crates that the source's Cargo.lock names, into DIR.
# Run by tools/build.sh and tools/update-pins.sh; see tools/cargo-vendor.sh.
set -eu
exec "$(dirname -- "$0")/../../../tools/cargo-vendor.sh" "$(dirname -- "$0")" "${1:?usage: sources.sh DIR}" \
    canopa-install-64eec61e13-vendor.tar.gz canopa-install-64eec61e13732d4e0230ae4d39a25b7addbd1431.tar.gz

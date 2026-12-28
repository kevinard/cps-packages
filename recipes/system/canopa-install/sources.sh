#!/bin/sh
# Write canopa-install-07ad7e93ba-vendor.tar.gz, the crates that the source's Cargo.lock names, into DIR.
# Run by tools/build.sh and tools/update-pins.sh; see tools/cargo-vendor.sh.
set -eu
exec "$(dirname -- "$0")/../../../tools/cargo-vendor.sh" "$(dirname -- "$0")" "${1:?usage: sources.sh DIR}" \
    canopa-install-07ad7e93ba-vendor.tar.gz canopa-install-07ad7e93bad8ad6f53c0fd542090dfb8c1a09816.tar.gz

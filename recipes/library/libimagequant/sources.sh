#!/bin/sh
# Write libimagequant-4.4.1-vendor.tar.gz, the crates that libimagequant-4.4.1-Cargo.lock names, into DIR.
# Run by tools/build.sh and tools/update-pins.sh; see tools/cargo-vendor.sh.
set -eu
exec "$(dirname -- "$0")/../../../tools/cargo-vendor.sh" "$(dirname -- "$0")" "${1:?usage: sources.sh DIR}" \
    libimagequant-4.4.1-vendor.tar.gz libimagequant-4.4.1.tar.gz libimagequant-4.4.1-Cargo.lock

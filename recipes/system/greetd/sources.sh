#!/bin/sh
# Write greetd-0.10.3-vendor.tar.gz, the crates that greetd's Cargo.lock names, into DIR.
# Run by tools/build.sh and tools/update-pins.sh; see tools/cargo-vendor.sh.
set -eu
exec "$(dirname -- "$0")/../../../tools/cargo-vendor.sh" "$(dirname -- "$0")" "${1:?usage: sources.sh DIR}" \
    greetd-0.10.3-vendor.tar.gz greetd-0.10.3.tar.gz

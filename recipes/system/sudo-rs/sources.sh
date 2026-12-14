#!/bin/sh
# Write sudo-rs-0.2.16-vendor.tar.gz, the crates that sudo-rs's Cargo.lock names, into DIR.
# Run by tools/build.sh and tools/update-pins.sh; see tools/cargo-vendor.sh.
set -eu
exec "$(dirname -- "$0")/../../../tools/cargo-vendor.sh" "$(dirname -- "$0")" "${1:?usage: sources.sh DIR}" \
    sudo-rs-0.2.16-vendor.tar.gz sudo-rs-0.2.16.tar.gz

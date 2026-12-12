#!/bin/sh
# Write thin-provisioning-tools-1.3.4-vendor.tar.gz, the crates that its Cargo.lock names, into DIR.
# Run by tools/build.sh and tools/update-pins.sh; see tools/cargo-vendor.sh.
set -eu
exec "$(dirname -- "$0")/../../../tools/cargo-vendor.sh" "$(dirname -- "$0")" "${1:?usage: sources.sh DIR}" \
    thin-provisioning-tools-1.3.4-vendor.tar.gz thin-provisioning-tools-1.3.4.tar.gz

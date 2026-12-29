#!/bin/sh
# Write canopa-install-c09b9aef2c-vendor.tar.gz, the crates that the source's Cargo.lock names, into DIR.
# Run by tools/build.sh and tools/update-pins.sh; see tools/cargo-vendor.sh.
set -eu
exec "$(dirname -- "$0")/../../../tools/cargo-vendor.sh" "$(dirname -- "$0")" "${1:?usage: sources.sh DIR}" \
    canopa-install-c09b9aef2c-vendor.tar.gz canopa-install-c09b9aef2c98746548680a3b0825b21181037ab1.tar.gz

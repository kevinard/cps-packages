#!/bin/sh
# Write canopa-compositor-0.1.0-vendor.tar.gz, the crates (and the Smithay fork)
# that the Niri fork's Cargo.lock names, into DIR.
# Run by tools/build.sh and tools/update-pins.sh; see tools/cargo-vendor.sh.
set -eu
exec "$(dirname -- "$0")/../../../tools/cargo-vendor.sh" "$(dirname -- "$0")" "${1:?usage: sources.sh DIR}" \
    canopa-compositor-0.1.0-vendor.tar.gz niri-6db15b7150183e114663141418c9e44c0880e0b5.tar.gz

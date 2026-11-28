#!/bin/sh
# Write librsvg-2.63.4-vendor.tar.zst, the crates that librsvg's Cargo.lock names, into DIR.
# Run by tools/build.sh and tools/update-pins.sh; see tools/cargo-vendor.sh.
set -eu
exec "$(dirname -- "$0")/../../../tools/cargo-vendor.sh" "$(dirname -- "$0")" "${1:?usage: sources.sh DIR}" \
    librsvg-2.63.4-vendor.tar.zst librsvg-2.63.4.tar.xz

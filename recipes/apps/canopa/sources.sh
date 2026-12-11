#!/bin/sh
# Write canopa-0.1.0-vendor.tar.gz, the crates (and the git forks: Iced, winit,
# exwlshelleventloop, reis, Niri's IPC crates) that Canopa's Cargo.lock names, into DIR.
# Run by tools/build.sh and tools/update-pins.sh; see tools/cargo-vendor.sh.
set -eu
exec "$(dirname -- "$0")/../../../tools/cargo-vendor.sh" "$(dirname -- "$0")" "${1:?usage: sources.sh DIR}" \
    canopa-0.1.0-vendor.tar.gz canopa-f31ba5b19f17d032556f9be4b0fee4271574f961.tar.gz

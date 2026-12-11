#!/bin/sh
# Write sbctl-0.18-vendor.tar.gz, the modules that sbctl's go.sum names, into DIR.
# Run by tools/build.sh and tools/update-pins.sh; see tools/go-vendor.sh.
set -eu
exec "$(dirname -- "$0")/../../../tools/go-vendor.sh" "$(dirname -- "$0")" "${1:?usage: sources.sh DIR}" \
    sbctl-0.18-vendor.tar.gz sbctl-0.18.tar.gz

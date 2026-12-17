#!/usr/bin/env bash
# Install published packages into a fresh scratch image and verify it.
#
# usage: tools/image.sh [--root DIR] [PACKAGE...]
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname -- "$0")/lib.sh"
cps=$(cps_binary)
cd -- "$top"
exec env CPS_TREE_CACHE=$cache "$cps" tree image "$@"

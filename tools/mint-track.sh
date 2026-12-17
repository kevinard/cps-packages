#!/usr/bin/env bash
# Start release track NAME from rolling canopa; see docs/tracks.md.
#
# usage: tools/mint-track.sh NAME
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname -- "$0")/lib.sh"
cps=$(cps_binary)
cd -- "$top"
exec env CPS_TREE_CACHE=$cache "$cps" tree mint-track "$@"

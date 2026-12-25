#!/usr/bin/env bash
# Start release track NAME from rolling canopa; see docs/tracks.md.
#
# usage: tools/mint-track.sh NAME
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname -- "$0")/lib.sh"
cd -- "$top"
exec "$top/tools/canopa-tools.sh" mint-track "$@"

#!/usr/bin/env bash
# Build and sign one recipe against the local catalog without publishing it.
#
# usage: tools/try.sh CATEGORY/NAME
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname -- "$0")/lib.sh"
cps=$(cps_binary)
cd -- "$top"
exec env CPS_TREE_CACHE=$cache CPS_DISTFILES="${CANOPA_DISTFILES:-}" "$cps" tree try "$@"

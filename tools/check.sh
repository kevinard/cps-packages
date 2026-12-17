#!/usr/bin/env bash
# Offline checks CI runs without building packages: pins, build order, and policy.
#
# usage: tools/check.sh [--distfiles]
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname -- "$0")/lib.sh"
cps=$(cps_binary)
cd -- "$top"
CPS_TREE_CACHE=$cache "$cps" tree check "$@"
"$top/tools/lint.sh"

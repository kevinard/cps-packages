#!/usr/bin/env bash
# Offline checks CI runs without building packages: pins, build order, and policy.
#
# usage: tools/check.sh [--distfiles]
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname -- "$0")/lib.sh"
cd -- "$top"
"$top/tools/canopa-tools.sh" check "$@"
"$top/tools/lint.sh"

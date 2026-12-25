#!/usr/bin/env bash
# Refresh manifest and source pins of recipes after editing them.
#
# usage: tools/update-pins.sh [PATH...]    (default: recipes)
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname -- "$0")/lib.sh"
cd -- "$top"
exec "$top/tools/canopa-tools.sh" update-pins "$@"

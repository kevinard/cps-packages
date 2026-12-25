#!/usr/bin/env bash
# Build and sign one recipe against the local catalog without publishing it.
#
# usage: tools/try.sh CATEGORY/NAME
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname -- "$0")/lib.sh"
cd -- "$top"
exec "$top/tools/canopa-tools.sh" try "$@"

#!/usr/bin/env bash
# Install published packages into a fresh scratch image and verify it.
#
# usage: tools/image.sh [--root DIR] [PACKAGE...]
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname -- "$0")/lib.sh"
cd -- "$top"
exec "$top/tools/canopa-tools.sh" image "$@"

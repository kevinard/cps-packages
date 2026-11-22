#!/usr/bin/env bash
# The checks CI runs, offline and without building anything:
#
#   1. every manifest pin and every pin of a checked-in source is current
#      (cps recipe repin --check), and with --distfiles also the pins of
#      downloaded sources in .cache/distfiles;
#   2. the tree has a build order (cps recipe order);
#   3. tools/lint.sh: no package content under /var, owners from docs/accounts.md,
#      recipe layout and naming.
#
# usage: tools/check.sh [--distfiles]
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname -- "$0")/lib.sh"
cps=$(cps_binary)
cd -- "$top"
sources=()
if [[ ${1:-} == --distfiles ]]; then
    sources=(--sources "$cache/distfiles")
elif (($#)); then
    die 'usage: tools/check.sh [--distfiles]'
fi
note 'checking recipe pins'
# Explicit paths also reject malformed recipes that directory discovery skips.
mapfile -d '' -t recipes < <(find recipes -type f \( -name build.kdl -o -name build.kdl.in \) -print0 | sort -z)
"$cps" recipe repin --check --manifests --local-sources "${sources[@]}" "${recipes[@]}"
note 'checking the build order'
"$cps" recipe order --explain "${recipes[@]}" > /dev/null
note 'linting recipes'
"$top/tools/lint.sh"
note 'all checks passed'

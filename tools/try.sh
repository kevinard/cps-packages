#!/usr/bin/env bash
# Build one recipe against the published stage 2 catalog without publishing
# it: the quick way to test a recipe change. Safe to run while tools/build.sh
# runs, and several at once. The build is signed with the builder key, so
# `tools/build.sh --stage self` publishes it instead of building the recipe
# again, as long as the recipe, the stage 2 catalog, cps and the worker
# configuration have not changed since.
#
# usage: tools/try.sh CATEGORY/NAME
#
# The recipe is copied to .cache/try/CATEGORY-NAME/recipe, its toolchain is
# pinned to the current catalog of .cache/stage2/repo, and the bundle goes to
# .cache/try/CATEGORY-NAME/bundle, with its reuse key in bundle.key. The
# build log is .cache/try/CATEGORY-NAME/build.log. On a release branch the
# recipe builds against the track's repository instead, under
# .cache/tracks/NAME/try (docs/tracks.md). Sources come from the
# recipe directory, CANOPA_DISTFILES (colon-separated directories) and
# .cache/distfiles, then from the recipe URLs. The toolchain packages must already be published.
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname -- "$0")/lib.sh"
(($# == 1)) || die "usage: tools/try.sh CATEGORY/NAME"
name=${1%/}
[[ -f $top/recipes/$name/build.kdl ]] || die "no recipe recipes/$name/build.kdl"
cps=$(cps_binary)
export CPS_WORKER_CONFIG=${CPS_WORKER_CONFIG:-$top/tools/bootstrap-worker.kdl}
repo=$canopa_dir/repo trust=$cache/keys/canopa.trust.json
[[ -f $repo/current && -f $trust ]] || die "no repository at $repo; run tools/build.sh first"

work=$try_dir/${name//\//-}
rm -rf -- "$work"
mkdir -p -- "$work/sources"
cp -a -- "$top/recipes/$name" "$work/recipe"
recipe=$work/recipe/build.kdl
# Committed recipes pin no catalog; pin the current stage 2 one, as
# tools/build.sh does in its staged copy.
awk -v zero="$unpinned" '
    /^        publisher "[^"]*" catalog-sha256=/ { next }
    { print }
    /^    toolchain solver="sat-v2" \{$/ { printf "        publisher \"canopa\" catalog-sha256=\"%s\" key-sha256=\"%s\"\n", zero, zero }
' "$recipe" > "$recipe.tmp"
mv -- "$recipe.tmp" "$recipe"
"$cps" recipe repin --toolchain-catalog "canopa=$(cat -- "$repo/current")" --trust-root "$trust" "$recipe" > /dev/null
config=$work/toolchain.kdl
printf 'schema-version 1 kind="toolchain-config"\npublisher "canopa" {\n    repository "%s"\n    trust-root "%s"\n}\n' \
    "$repo" "$trust" > "$config"

IFS=: read -r -a dist <<< "${CANOPA_DISTFILES:-}"
dist+=("$cache/distfiles")
while IFS= read -r source; do
    if [[ -f $top/recipes/$name/$source ]]; then
        cp -- "$top/recipes/$name/$source" "$work/sources/"
        continue
    fi
    for dir in "${dist[@]}"; do
        if [[ -n $dir && -f $dir/$source ]]; then
            cp --reflink=auto -- "$dir/$source" "$work/sources/"
            break
        fi
    done
done < <(sed -n 's/^    source "\([^"]*\)".*/\1/p' "$recipe")
if [[ -x $top/recipes/$name/sources.sh ]]; then
    "$top/recipes/$name/sources.sh" "$work/sources"
fi

log=$work/build.log
if ! "$cps" source fetch --from "$work/sources" --cache "$cache/sources" "$recipe" > "$log" 2>&1; then
    note "source fetch failed for $name; see $log"
    tail -n 25 -- "$log" >&2
    exit 1
fi
keypair builder
if ! cps_build "$scratch_dir/try-${name//\//-}" --toolchain-config "$config" --source-cache "$cache/sources" \
    --key "$cache/keys/builder.der" --output "$work/bundle" "$recipe" >> "$log" 2>&1; then
    note "build failed for $name; last lines of $log:"
    tail -n 25 -- "$log" >&2
    exit 1
fi
build_key "$recipe" > "$work/bundle.key"
note "built $name into $work/bundle"

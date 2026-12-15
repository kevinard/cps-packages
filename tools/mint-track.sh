#!/usr/bin/env bash
# Start release track NAME from the rolling canopa that this checkout of
# main built; see docs/tracks.md.
#
# usage: tools/mint-track.sh NAME
#
# NAME is numeric, such as 2027. Every recipe at HEAD must be published in
# .cache/stage2, as after a `tools/build.sh --stage self` that built nothing
# more. The script then, holding canopa's publish lock:
#
#   1. starts .cache/tracks/NAME/repo from canopa's current catalog with
#      `cps repo branch`, with canopa's keys and publish policy;
#   2. links canopa's bundles into .cache/tracks/NAME/bundles, so the track
#      builds only what changes on its branch;
#   3. tags HEAD track/NAME, with the catalog in the tag message, and
#      creates the branch release/NAME from it with a TRACK file.
#
# It pushes nothing. Push the tag and the branch when the track is to be
# published.
set -euo pipefail
umask 022
# shellcheck source=lib.sh
source "$(dirname -- "$0")/lib.sh"
(($# == 1)) || die 'usage: tools/mint-track.sh NAME'
name=$1
[[ $name =~ ^[0-9]+$ ]] || die "a track name is numeric, such as 2027, so its versions order as revisions"
[[ -z $track ]] || die "mint from a checkout of main, not from track $track"
cd -- "$top"
stage2=$cache/stage2 dest=$cache/tracks/$name
[[ -f $stage2/independent ]] || die 'canopa does not build itself yet; run tools/build.sh first'
[[ ! -e $dest ]] || die "$dest already exists"
! git rev-parse -q --verify "refs/tags/track/$name" > /dev/null || die "tag track/$name already exists"
! git rev-parse -q --verify "refs/heads/release/$name" > /dev/null || die "branch release/$name already exists"
[[ -z $(git status --porcelain -- recipes) ]] || die 'commit or discard the changes in recipes/ first'
cps=$(cps_binary)

# Publication takes this lock, so the catalog and the bundles stay together.
exec {lock}> "$stage2/publish.lock"
flock -n "$lock" || die 'canopa is publishing; mint once the build finishes'
catalog=$(cat -- "$stage2/repo/current")

unbuilt=()
while IFS= read -r -d '' recipe; do
    dir=${recipe#recipes/}
    dir=${dir%/build.kdl}
    bundle=$stage2/bundles/${dir//\//-}
    [[ -f $bundle.published && -f $bundle.recipe && $(cat -- "$bundle.recipe") == "$(sha "$recipe")" ]] \
        || unbuilt+=("$dir")
done < <(find recipes -name build.kdl -print0 | sort -z)
((${#unbuilt[@]} == 0)) || die "canopa has not published these recipes as HEAD has them: ${unbuilt[*]}"

mkdir -p -- "$dest"
"$cps" repo branch --repo "$dest/repo" --from "$stage2/repo" --catalog "$catalog" \
    --track "$name" --key "$cache/keys/canopa.der"
cp -- "$stage2/repo/publish-policy.kdl" "$stage2/repo/builder-public.der" "$dest/repo/"
cp -al -- "$stage2/bundles" "$dest/bundles"
python3 "$top/tools/stage.py" published "$dest/bundles"

git tag -a "track/$name" -m "Track $name from canopa catalog $catalog"
# Commit TRACK on top of the tag without touching this checkout.
tmp=$(mktemp -d)
trap 'rm -rf -- "$tmp"' EXIT
index=$tmp/index
GIT_INDEX_FILE=$index git read-tree "track/$name^{tree}"
GIT_INDEX_FILE=$index git update-index --add --cacheinfo "100644,$(printf '%s\n' "$name" | git hash-object -w --stdin),TRACK"
commit=$(git commit-tree "$(GIT_INDEX_FILE=$index git write-tree)" -p "track/$name^{commit}" -m "Start release track $name")
git branch "release/$name" "$commit"
note "minted track $name from canopa catalog $catalog"
note "build it from a worktree of release/$name with CANOPA_CACHE=$cache"

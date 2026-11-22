#!/usr/bin/env bash
# Refresh the pins of recipes after editing them, like updpkgsums: manifest
# digests, and the size and digest of every source, from the files next to
# each recipe and from downloads of its source URLs.
#
# usage: tools/update-pins.sh [PATH...]    (default: recipes)
#
# Downloads go to .cache/distfiles/NAME and are reused. A recipe directory
# with an executable sources.sh generates its sources there instead (see
# recipes/system/cps). Toolchain pins are not touched: they name a seed
# catalog, see docs/bootstrap.md.
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname -- "$0")/lib.sh"
cps=$(cps_binary)
(($#)) || set -- "$top/recipes"
distfiles=$cache/distfiles
mkdir -p -- "$distfiles"

order_file=$(mktemp "$cache/.recipe-order.XXXXXXXX")
trap 'rm -f -- "$order_file"' EXIT
"$cps" recipe order "$@" > "$order_file"
mapfile -t recipes < "$order_file"
rm -f -- "$order_file"
trap - EXIT
for recipe in "${recipes[@]}"; do
    [[ $recipe == *.in ]] && continue
    dir=$(dirname -- "$recipe")
    if [[ -x $dir/sources.sh ]]; then
        "$dir/sources.sh" "$distfiles"
    fi
    # source "NAME" ... {
    #     url "URL"
    # }
    # prints "NAME URL" for each URL, in the order the recipe tries them.
    awk '
        /^    source "[^"]*".* \{$/ { split($0, field, "\""); name = field[2]; next }
        /^    \}$/ { name = ""; next }
        name != "" && /^        url "[^"]*"$/ { split($0, field, "\""); print name, field[2] }
    ' "$recipe" |
    while read -r name url; do
        [[ -f $dir/$name || -f $distfiles/$name ]] && continue
        # Like cps, follow only HTTPS redirects, and fall back to the next URL.
        note "downloading $url"
        if curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' \
            --max-redirs 10 -o "$distfiles/$name.part" -- "$url"; then
            mv -- "$distfiles/$name.part" "$distfiles/$name"
        else
            rm -f -- "$distfiles/$name.part"
        fi
    done
    while read -r name; do
        [[ -f $dir/$name || -f $distfiles/$name ]] || die "$recipe: could not download $name from any URL"
    done < <(awk '/^    source "[^"]*".* \{$/ { split($0, field, "\""); print field[2] }' "$recipe")
done
"$cps" recipe repin --manifests --local-sources --sources "$distfiles" "$@"

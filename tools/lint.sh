#!/usr/bin/env bash
# Policy checks for the recipe tree that cps itself does not make. See
# CONTRIBUTING.md for the rules.
#
#   - recipes live at recipes/CATEGORY/NAME/build.kdl (or build.kdl.in for a
#     recipe that still waits for a pin), and one of their manifests
#     produces the package CATEGORY/NAME
#   - every manifest is published by "canopa"
#   - a toolchain pins "canopa" alone and names no publisher in a request:
#     tools/build.sh sets each stage's publishers (docs/bootstrap.md)
#   - no manifest ships or collects anything under /var
#   - every owner and group a manifest names is in docs/accounts.md
#   - a concrete recipe or manifest has no @PLACEHOLDER@ left
#   - a source without a URL is checked in next to its recipe, unless the
#     recipe's sources.sh generates it
#   - system/kernel-initrd follows the system/kernel version
#   - on main no revision carries a track suffix; on a release branch every
#     recipe changed since its track/NAME tag carries .NAME.N
#     (docs/tracks.md)
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname -- "$0")/lib.sh"
cd -- "$top"

categories='apps build devel library system'
status=0
fail() { printf 'lint: %s\n' "$*" >&2; status=1; }

# The listed accounts: the first column of the table rows in docs/accounts.md
# that come after its "## Accounts" heading and before the next heading.
accounts=$(awk -F'|' '/^## / { listed = ($0 == "## Accounts") } listed && NF > 4 && $2 !~ /Name|---/ { gsub(/ /, "", $2); print $2 }' docs/accounts.md)

while IFS= read -r -d '' file; do
    kind=$(sed -n '1s/^schema-version 1 kind="\([^"]*\)".*/\1/p' "$file")
    rel=${file#recipes/}
    case $kind in
        build-recipe)
            dir=${rel%/*}
            category=${dir%%/*}
            base=${rel##*/}
            [[ $base == build.kdl || $base == build.kdl.in ]] \
                || fail "$file: name a recipe build.kdl, one per directory"
            [[ $dir == */* && $dir != */*/* ]] || fail "$file: recipes live at recipes/CATEGORY/NAME/"
            [[ " $categories " == *" $category "* ]] || fail "$file: unknown category $category ($categories)"
            produced=$(sed -n 's/^    manifest "\([^"]*\)".*/\1/p' "$file" | while read -r manifest; do
                for candidate in "recipes/$dir/$manifest" "recipes/$dir/$manifest.in"; do
                    [[ -f $candidate ]] && sed -n 's/^package "\([^"]*\)".*/\1/p' "$candidate"
                done
            done || true)
            grep -Fxq "$dir" <<< "$produced" || fail "$file: no manifest produces package $dir"
            pins=$(sed -n 's/^        publisher "\([^"]*\)" catalog-sha256=.*/\1/p' "$file")
            [[ $pins == canopa ]] || fail "$file: the toolchain pins publishers $(tr '\n' ' ' <<< "$pins")instead of canopa alone"
            if grep -nE '^        package "cps://' "$file"; then
                fail "$file: a toolchain request names a publisher; use an ordinary or a bootstrap=#true request"
            fi
            # A source line that opens no block lists no URL. A template
            # waits for its source as it waits for its pins.
            if [[ $file != *.in && ! -x recipes/$dir/sources.sh ]]; then
                while IFS= read -r name; do
                    [[ -f recipes/$dir/$name ]] \
                        || fail "$file: source $name has no URL and is not checked in next to the recipe"
                done < <(sed -n 's/^    source "\([^"]*\)"[^{]*$/\1/p' "$file")
            fi
            ;;
        package-manifest)
            grep -q '^package "[^"]*" publisher="canopa"' "$file" || fail "$file: publisher must be canopa"
            if grep -nE '^ *(file|dir|symlink|hardlink|collect) "var(/|")' "$file"; then
                fail "$file: packages never ship files under /var; use tmpfiles.d"
            fi
            # mediate also has a group property, so only actions count.
            for name in $(grep -E '^ *(file|dir|symlink|collect) ' "$file" | grep -oE ' (owner|group)="[^"]*"' | cut -d'"' -f2 | sort -u); do
                grep -Fxq "$name" <<< "$accounts" || fail "$file: account $name is not listed in docs/accounts.md"
            done
            ;;
        *) continue ;;
    esac
    # Placeholders are pins and properties. A script body may use @NAME@
    # itself, as configure substitutions do, so it is not checked.
    if [[ $file != *.in ]] && awk '/^    script """/ { body = 1 } !body { print FNR ": " $0 } /^    """/ { body = 0 }' "$file" \
        | grep -E '="?@[A-Z][A-Z0-9_]*@|^[0-9]+: *@[A-Z][A-Z0-9_]*@ *$'; then
        fail "$file: a concrete file has a template placeholder"
    fi
done < <(find recipes -type f \( -name '*.kdl' -o -name '*.kdl.in' \) -print0 | sort -z)

# The firmware splits: system/linux-firmware-other drops what the other
# system/linux-firmware-* recipes keep, one `split+=(...)` line per
# `keep=(...)` line, or two packages ship a file or none does.
firmware_patterns() { sed -n "s/^ *$1=(\(.*\))$/\1/p" "${@:2}" | tr ' ' '\n' | sort; }
kept=$(firmware_patterns keep recipes/system/linux-firmware-*/build.kdl)
dropped=$(firmware_patterns 'split+' recipes/system/linux-firmware-other/build.kdl)
if [[ $kept != "$dropped" ]]; then
    fail "recipes/system/linux-firmware-other/build.kdl: its split lists differ from the keep lists of the splits:"
    diff <(echo "$kept") <(echo "$dropped") >&2 || true
fi

# system/kernel, system/kernel-unsigned, and system/kernel-initrd move
# together: kernel attaches signatures to kernel-unsigned's exact build, and
# kernel-initrd holds that build's modules.
kernel_version=$(sed -n 's/^    version "\([^"]*\)".*/\1/p' recipes/system/kernel/build.kdl)
kernel_release=$(sed -n 's/^    test "\$release" = \(.*\)$/\1/p' recipes/system/kernel/build.kdl)
unsigned_version=$(sed -n 's/^    version "\([^"]*\)".*/\1/p' recipes/system/kernel-unsigned/build.kdl)
unsigned_release=$(sed -n 's/^    test "\$release" = \(.*\)$/\1/p' recipes/system/kernel-unsigned/build.kdl)
[[ $unsigned_version == "$kernel_version" ]] \
    || fail "recipes/system/kernel/build.kdl: version $kernel_version differs from system/kernel-unsigned ($unsigned_version)"
[[ $unsigned_release == "$kernel_release" ]] \
    || fail "recipes/system/kernel/build.kdl: release $kernel_release differs from system/kernel-unsigned ($unsigned_release)"
grep -Fq "source \"kernel-$kernel_version-signatures.tar.zst\"" recipes/system/kernel/build.kdl \
    || fail "recipes/system/kernel/build.kdl: source must be kernel-$kernel_version-signatures.tar.zst"
grep -Fxq "    require \"system/kernel\" version=\"=$kernel_version\"" recipes/system/kernel-initrd/package.kdl \
    || fail "recipes/system/kernel-initrd/package.kdl: require system/kernel version =$kernel_version, and bump the recipe"
grep -Fxq "    release=$kernel_release" recipes/system/kernel-initrd/build.kdl \
    || fail "recipes/system/kernel-initrd/build.kdl: the kernel release is $kernel_release"
grep -Fq "usr/lib/modules/$kernel_release/initrd" recipes/system/kernel-initrd/package.kdl \
    || fail "recipes/system/kernel-initrd/package.kdl: collect usr/lib/modules/$kernel_release/initrd"
# Track suffixes. A recipe's NOTES.md is not built, so it may change freely.
if [[ -z $track ]]; then
    while IFS= read -r line; do
        fail "${line%%:*}: revision ${line##*-} has a track suffix; main uses plain revisions"
    done < <(grep -rE --include=build.kdl --include=build.kdl.in '^    version "[^"]*-[0-9]+\.[0-9.]+"' recipes \
        | sed -E 's/^([^:]*):    version "([^"]*)".*/\1:\2/')
elif ! git rev-parse -q --verify "refs/tags/track/$track" > /dev/null; then
    fail "no tag track/$track to compare the recipes with; fetch the tags"
else
    while IFS= read -r dir; do
        recipe=recipes/$dir/build.kdl
        [[ -f $recipe ]] || continue
        version=$(sed -n 's/^    version "\([^"]*\)".*/\1/p' "$recipe")
        [[ $version =~ -[0-9]+\.$track\.[0-9]+$ ]] \
            || fail "$recipe: changed since track/$track, so its revision needs the suffix .$track.N, not $version (python3 tools/stage.py bump)"
    done < <({ git diff --name-only "track/$track" -- recipes; git ls-files --others --exclude-standard -- recipes; } \
        | grep -v '/NOTES\.md$' | cut -d/ -f2,3 | sort -u)
fi
exit "$status"

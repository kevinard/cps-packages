#!/usr/bin/env bash
# Rebuild the published system/kernel-unsigned tree for livepatching.
#
# usage: tools/kernel-livepatch.sh DIR [-- COMMAND...]
#
# `cps kernel livepatch build` needs a configured kernel build tree whose
# vmlinux has the deployed kernel's GNU build ID. system/kernel-unsigned is
# reproducible, so this script recreates that tree instead of archiving it:
# it runs the published recipe's own script, up to `make bzImage modules`,
# under `cps develop` with the recipe's pinned toolchain and sources, with
# DIR mounted at /build/workspace. It copies the published vmlinux to
# DIR/vmlinux and fails if the rebuilt one has another build ID.
#
# COMMAND, if given, then runs in the same environment, in the kernel tree,
# with the recipe's kbuild variables exported. The toolchain has cps and
# patchutils, so a livepatch builds in place (files it reads, such as the
# patches and the signing key, must be under DIR):
#
#   tools/kernel-livepatch.sh /srv/klp -- cps kernel livepatch build \
#       --kernel-tree . --vmlinux ../vmlinux --module canopa_lp_1 \
#       --signing-key ../key.pem --signing-cert ../cert.pem \
#       --publisher canopa --package livepatch/kernel-lp-1 --version 1.0-1 \
#       --output ../out ../fix.patch
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname -- "$0")/lib.sh"

(($# >= 1)) || die 'usage: tools/kernel-livepatch.sh DIR [-- COMMAND...]'
dir=$1
shift
if (($# > 0)); then
    [[ $1 == -- ]] || die 'usage: tools/kernel-livepatch.sh DIR [-- COMMAND...]'
    shift
fi
mkdir -p -- "$dir"
dir=$(cd -- "$dir" && pwd)

if [[ -n $track ]]; then
    tree_dir=$cache/tracks/$track
else
    tree_dir=$cache/rolling
fi
bundle=$tree_dir/bundles/system-kernel-unsigned
recipe=$bundle/build.kdl
[[ -f $recipe ]] || die "no published system/kernel-unsigned build in $bundle"
release=$(sed -n 's/^    test "\$release" = \(.*\)$/\1/p' "$recipe")
[[ -n $release ]] || die "$recipe names no kernel release"
published_vmlinux=$bundle/proto/usr/lib/debug/kernel-unsigned/$release/vmlinux
[[ -f $published_vmlinux ]] || die "missing $published_vmlinux"

cps=$(cps_binary)
mkdir -p -- "$cache/tmp"
work=$(mktemp -d "$cache/tmp/kernel-livepatch.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT

# The recipe's sources at their recipe paths: the files next to the recipe
# and the downloads. cps develop checks each against its pin.
mkdir -p -- "$work/sources"
while IFS= read -r name; do
    cp --reflink=auto -- "$(recipe_source "$top/recipes/system/kernel-unsigned" "" "$name" "$work")" \
        "$work/sources/$name"
done < <(sed -n 's/^    source "\([^"]*\)".*/\1/p' "$recipe")
cat > "$work/toolchain.kdl" <<EOF
schema-version 1 kind="toolchain-config"
publisher "canopa" {
    repository $(kdl_string "$tree_dir/repo")
    trust-root $(kdl_string "$cache/keys/canopa.trust.json")
}
EOF

develop() {
    "$cps" develop --toolchain-config "$work/toolchain.kdl" --sources "$work/sources" \
        --workspace "$dir" "$recipe" -- "$@"
}

build_id() {
    readelf -n -- "$1" | sed -n 's/^ *Build ID: //p'
}

# The script's prefix up to the kernel build, run once. env.sh keeps its
# exports (ARCH, LOCALVERSION, KBUILD_BUILD_*, RUST_LIB_SRC) for COMMAND.
if [[ ! -f $dir/.prepared ]]; then
    note "rebuilding $release in $dir"
    develop sh -euc '
        cd /build/workspace
        sed "/^make bzImage modules\$/q" /recipe/build.sh > prepare.sh
        grep -qx "make bzImage modules" prepare.sh
        grep "^export " prepare.sh > env.sh
        sh -eu prepare.sh
    '
    cp -- "$published_vmlinux" "$dir/vmlinux"
    touch -- "$dir/.prepared"
fi
tree=$(find "$dir" -mindepth 2 -maxdepth 2 -name vmlinux -path "$dir/linux-*/vmlinux" -print -quit)
[[ -n $tree ]] || die "no kernel tree with a vmlinux in $dir"
want=$(build_id "$dir/vmlinux")
got=$(build_id "$tree")
[[ -n $want && $want == "$got" ]] \
    || die "rebuilt vmlinux has build ID ${got:-none}, the published one ${want:-none}"
note "$tree matches the published $release (build ID $want)"

if (($# > 0)); then
    tree_name=${tree#"$dir"/}
    tree_name=${tree_name%/vmlinux}
    develop sh -euc 'cd /build/workspace && . ./env.sh && cd "$0" && exec "$@"' "$tree_name" "$@"
fi

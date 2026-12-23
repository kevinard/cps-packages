#!/usr/bin/env bash
# Rebuild the published system/kernel-unsigned tree and run a command in it,
# for building livepatches.
#
# usage: tools/kernel-livepatch.sh DIR [-- COMMAND...]
#
# `cps kernel livepatch build` needs a configured kernel build tree whose
# vmlinux has the deployed kernel's GNU build ID. system/kernel-unsigned is
# reproducible, so this script recreates that tree instead of archiving it:
# under `cps develop`, with the published recipe's pinned toolchain and
# sources, it runs the recipe's own script up to `make bzImage modules`.
# The DWARF in vmlinux records the build directory, so the tree must be at
# the recipe's path (/build/linux-VERSION), which does not outlive the
# session: every run rebuilds the kernel (about as long as the recipe's
# build), checks that the rebuilt vmlinux has the published build ID, and
# then runs COMMAND in the tree with the recipe's kbuild variables exported.
#
# DIR is mounted at /build/workspace; the published vmlinux is copied to
# DIR/vmlinux. Files COMMAND reads or writes, such as the patches, the
# signing key and the output, belong under DIR. The toolchain has cps and
# patchutils:
#
#   tools/kernel-livepatch.sh /srv/klp -- cps kernel livepatch build \
#       --kernel-tree . --vmlinux /build/workspace/vmlinux \
#       --module canopa_lp_1 --signing-key /build/workspace/key.pem \
#       --signing-cert /build/workspace/cert.pem --publisher canopa \
#       --package livepatch/kernel-lp-1 --version 1.0-1 \
#       --output /build/workspace/out /build/workspace/fix.patch
#
# Without COMMAND, the script only checks that the published kernel rebuilds.
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname -- "$0")/lib.sh"

usage='usage: tools/kernel-livepatch.sh DIR [-- COMMAND...]'
(($# >= 1)) || die "$usage"
dir=$1
shift
if (($# > 0)); then
    [[ $1 == -- ]] || die "$usage"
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
[[ -f $bundle/build.kdl ]] || die "no published system/kernel-unsigned build in $bundle"
release=$(sed -n 's/^    test "\$release" = \(.*\)$/\1/p' "$bundle/build.kdl")
[[ -n $release ]] || die "$bundle/build.kdl names no kernel release"
published_vmlinux=$bundle/proto/usr/lib/debug/kernel-unsigned/$release/vmlinux
[[ -f $published_vmlinux ]] || die "missing $published_vmlinux"
cp -- "$published_vmlinux" "$dir/vmlinux"
want=$(readelf -n -- "$dir/vmlinux" | sed -n 's/^ *Build ID: //p')
[[ -n $want ]] || die "$published_vmlinux has no build ID"

cps=$(cps_binary)
mkdir -p -- "$cache/tmp"
work=$(mktemp -d "$cache/tmp/kernel-livepatch.XXXXXXXX")
trap 'chmod -R u+rwx -- "$work"; rm -rf -- "$work"' EXIT

# The published recipe beside its manifest templates, as cps develop reads
# them, and its sources at their recipe paths (checked against their pins).
mkdir -p -- "$work/recipe" "$work/sources" "$work/scratch"
cp -- "$bundle/build.kdl" "$bundle"/templates/* "$work/recipe/"
while IFS= read -r name; do
    cp --reflink=auto -- "$(recipe_source "$top/recipes/system/kernel-unsigned" "" "$name" "$work")" \
        "$work/sources/$name"
done < <(sed -n 's/^    source "\([^"]*\)".*/\1/p' "$bundle/build.kdl")
cat > "$work/toolchain.kdl" <<EOF
schema-version 1 kind="toolchain-config"
publisher "canopa" {
    repository $(kdl_string "$tree_dir/repo")
    trust-root $(kdl_string "$cache/keys/canopa.trust.json")
}
EOF

note "rebuilding $release (build ID $want)"
# cps develop stages /build under TMPDIR: on the cache's disk, since a
# kernel tree with DWARF does not fit in RAM.
TMPDIR=$work/scratch "$cps" develop --toolchain-config "$work/toolchain.kdl" \
    --sources "$work/sources" --workspace "$dir" "$work/recipe/build.kdl" -- \
    sh -euc '
        want=$1 release=$2
        shift 2
        cd /build
        sed "/^make bzImage modules\$/q" /recipe/build.sh > /build/prepare.sh
        grep -qx "make bzImage modules" /build/prepare.sh
        . /build/prepare.sh
        got=$(readelf -n vmlinux | sed -n "s/^ *Build ID: //p")
        [ "$got" = "$want" ] || {
            echo "rebuilt vmlinux has build ID ${got:-none}, the published one $want" >&2
            exit 1
        }
        echo "==> $PWD matches the published $release" >&2
        [ $# -eq 0 ] || "$@"
    ' sh "$want" "$release" "$@"

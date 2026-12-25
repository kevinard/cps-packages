#!/usr/bin/env bash
# Run a command in a kernel tree configured as the published
# system/kernel-unsigned, for building livepatches.
#
# usage: tools/kernel-livepatch.sh DIR [-- COMMAND...]
#
# canopa-tools' scripts/livepatch-build.sh compares a kernel built with and
# without the patch. klp-build makes both builds itself, starting with `make clean`, so
# all it needs from the published kernel is what went into it. Under
# `cps develop`, with the published recipe's pinned toolchain and sources,
# this script runs the recipe's own script up to the configuration, checks
# that .config and the release are the published ones, and adds the published
# vmlinux, whose GNU build ID names the kernel to patch. It then runs COMMAND
# in the tree, at the recipe's path, with the recipe's kbuild variables
# exported.
#
# DIR is mounted at /build/workspace; livepatch-build.sh and the published
# vmlinux and config are copied there. Files COMMAND reads or writes, such as
# the patches, the signing key and the output, belong under DIR:
#
#   tools/kernel-livepatch.sh /srv/klp -- bash /build/workspace/livepatch-build.sh \
#       --kernel-tree . --vmlinux /build/workspace/vmlinux \
#       --module canopa_lp_1 --signing-key /build/workspace/key.pem \
#       --signing-cert /build/workspace/cert.pem --publisher canopa \
#       --package livepatch/kernel-lp-1 --version 1.0-1 \
#       --output /build/workspace/out /build/workspace/fix.patch
#
# Without COMMAND, the script only checks the configuration.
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
published_config=$bundle/proto/usr/lib/kernel-unsigned/$release/config
[[ -f $published_config ]] || die "missing $published_config"
cp -- "$published_config" "$dir/config"
tools=$("$top/tools/canopa-tools.sh" --dir)
cp -- "$tools/scripts/livepatch-build.sh" "$dir/"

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

note "configuring $release"
# cps develop stages /build under TMPDIR: on the cache's disk, since the
# object files of a kernel do not fit in RAM.
TMPDIR=$work/scratch "$cps" develop --toolchain-config "$work/toolchain.kdl" \
    --sources "$work/sources" --workspace "$dir" "$work/recipe/build.kdl" -- \
    sh -euc '
        release=$1
        shift
        cd /build
        grep -qx "make bzImage modules" /recipe/build.sh
        sed "/^make bzImage modules\$/,\$d" /recipe/build.sh > /build/prepare.sh
        . /build/prepare.sh
        cmp .config /build/workspace/config
        make include/config/kernel.release
        [ "$(cat include/config/kernel.release)" = "$release" ]
        cp /build/workspace/vmlinux vmlinux
        echo "==> $PWD is configured as the published $release" >&2
        [ $# -eq 0 ] || "$@"
    ' sh "$release" "$@"

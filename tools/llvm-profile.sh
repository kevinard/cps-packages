#!/usr/bin/env bash
# Train library/llvm's PGO profile and pin it in the recipe.
#
# usage: tools/llvm-profile.sh
#
# library/llvm builds its shipped stage with a pinned profile,
# recipes/library/llvm/llvm.profdata.xz, so the build stays reproducible:
# training runs vary in their counts (Clang hashes pointers and inode
# numbers), and any change in the profile changes the compiled code. Run
# this after changing the recipe's sources or configuration, such as for a
# new LLVM release; the recipe's build fails on a profile that no longer
# matches its sources (-Werror=profile-instr-out-of-date).
#
# Under `cps develop`, with the recipe's toolchain and sources, it runs the
# recipe's script up to the shipped build (stage 1, and the shipped
# configuration's functions), builds Clang and lld instrumented in the
# shipped configuration, and trains them: they build LLVM's Support, Core
# and X86 code generator libraries, link llvm-tblgen, and compile SQLite's
# amalgamation. It then writes the merged profile into the recipe directory
# and repins the recipe. It takes about as long as the recipe's own build.
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname -- "$0")/lib.sh"
(($# == 0)) || die 'usage: tools/llvm-profile.sh'
recipe_dir=$top/recipes/library/llvm
if [[ -n $track ]]; then
    tree_dir=$cache/tracks/$track
else
    tree_dir=$cache/rolling
fi
[[ -f $tree_dir/repo/current ]] || die "no published catalog in $tree_dir/repo"
environment=$(sed -n 's/^    worker-environment "\([^"]*\)"$/\1/p' "$top/repo.kdl")
[[ -n $environment ]] || die "$top/repo.kdl names no worker-environment"
cps=$(cps_binary)
mkdir -p -- "$cache/tmp"
work=$(mktemp -d "$cache/tmp/llvm-profile.XXXXXXXX")
trap 'chmod -R u+rwx -- "$work"; rm -rf -- "$work"' EXIT
mkdir -p -- "$work/recipe" "$work/sources" "$work/scratch" "$work/workspace"

# A copy of the recipe beside its manifest templates, pinned to the current
# catalog, with its sources at their recipe paths. The first profile does
# not exist yet: an empty file stands in, and the copy's source pins are
# recomputed from these files, since only the training uses the copy.
cp -- "$recipe_dir"/* "$work/recipe/"
while IFS= read -r name; do
    if [[ $name == llvm.profdata.xz && ! -f $recipe_dir/$name ]]; then
        : > "$work/sources/$name"
    else
        cp --reflink=auto -- "$(recipe_source "$recipe_dir" "" "$name" "$work")" "$work/sources/$name"
    fi
done < <(sed -n 's/^    source "\([^"]*\)".*/\1/p' "$recipe_dir/build.kdl")
"$cps" recipe repin --toolchain-catalog "canopa=$(< "$tree_dir/repo/current")" \
    --trust-root "$cache/keys/canopa.trust.json" "$work/recipe/build.kdl" >/dev/null
"$cps" recipe repin --sources "$work/sources" "$work/recipe/build.kdl" >/dev/null
cat > "$work/toolchain.kdl" <<EOF
schema-version 1 kind="toolchain-config"
publisher "canopa" {
    repository $(kdl_string "$tree_dir/repo")
    trust-root $(kdl_string "$cache/keys/canopa.trust.json")
}
EOF
cat > "$work/worker.kdl" <<EOF
schema-version 1 kind="build-worker"
worker {
    environment $(kdl_string "$environment")
}
EOF

note "training the library/llvm profile"
# cps develop stages /build under TMPDIR: on the cache's disk, since the
# stage 1 and instrumented trees do not fit in RAM.
TMPDIR=$work/scratch "$cps" develop --toolchain-config "$work/toolchain.kdl" \
    --worker-config "$work/worker.kdl" --sources "$work/sources" \
    --workspace "$work/workspace" "$work/recipe/build.kdl" -- \
    bash -euo pipefail -c '
        cd /build
        marker="# The shipped build, by stage 1 with the profile and ThinLTO. The"
        sed "/^$marker\$/,\$d" /recipe/build.sh > /build/prepare.sh
        grep -qx "shipped() {" /build/prepare.sh
        [ "$(wc -l < /build/prepare.sh)" -lt "$(wc -l < /recipe/build.sh)" ]
        . /build/prepare.sh

        # Clang and lld in the shipped configuration, instrumented. Atomic
        # counter updates keep the worker threads of lld from losing counts.
        instr=/build/instrumented
        CFLAGS="$CFLAGS -fprofile-update=atomic" CXXFLAGS="$CXXFLAGS -fprofile-update=atomic" \
            cmake -S llvm -B "$instr" -G Ninja $(clang_args) $(shipped) -D LLVM_BUILD_INSTRUMENTED=IR \
            -D LLVM_BUILD_RUNTIME=OFF -D LLVM_INCLUDE_TESTS=OFF -D LLVM_PARALLEL_LINK_JOBS=2 -W no-author
        ninja -C "$instr" -j "$CPS_BUILD_JOBS" clang lld

        # The training, as the perf-training of upstream does with Support
        # alone, plus a large C file. Each process adds its counts.
        cmake -S llvm -B /build/train -G Ninja -D CMAKE_BUILD_TYPE=Release \
            -D CMAKE_C_COMPILER="$instr/bin/clang" -D CMAKE_CXX_COMPILER="$instr/bin/clang++" \
            -D CMAKE_AR="$stage1/bin/llvm-ar" -D CMAKE_RANLIB="$stage1/bin/llvm-ranlib" -D LLVM_USE_LINKER=lld \
            -D LLVM_TARGETS_TO_BUILD="X86;BPF" -D LLVM_INCLUDE_TESTS=OFF -D LLVM_INCLUDE_BENCHMARKS=OFF -W no-author
        ninja -C /build/train -j "$CPS_BUILD_JOBS" LLVMSupport LLVMCore LLVMX86CodeGen llvm-tblgen
        tar -xf "$CPS_SOURCES/sqlite-autoconf-3540100.tar.gz" -C /build
        "$instr/bin/clang" $CFLAGS -c /build/sqlite-autoconf-3540100/sqlite3.c -o /build/sqlite3.o
        "$stage1/bin/llvm-profdata" merge -output=/build/llvm.profdata "$instr"/profiles/*.profraw
        xz -9e -T1 -c /build/llvm.profdata > /build/workspace/llvm.profdata.xz
    '

cp -- "$work/workspace/llvm.profdata.xz" "$recipe_dir/llvm.profdata.xz"
"$cps" recipe repin --local-sources "$recipe_dir/build.kdl"
note "pinned $recipe_dir/llvm.profdata.xz ($(stat -c %s "$recipe_dir/llvm.profdata.xz") bytes)"

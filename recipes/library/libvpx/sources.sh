#!/usr/bin/env bash
# Write libvpx-1.17.0-test-data.tar.zst into DIR: the test vectors that
# libvpx's test/test-data.mk lists outside its conditional blocks, which
# add the performance and high bit depth tests this recipe does not
# configure. Each file is checked against test/test-data.sha1 and kept in
# .cache/distfiles/libvpx-test-data/, so it downloads once. The archive holds
# test-data/NAME, packed reproducibly like tools/cargo-vendor.sh does.
# Run by tools/build.sh and tools/update-pins.sh.
#
# usage: sources.sh DIR
set -euo pipefail
here=$(cd -- "$(dirname -- "$0")" && pwd)
# shellcheck source=../../../tools/lib.sh
source "$here/../../../tools/lib.sh"
(($# == 1)) || die 'usage: sources.sh DIR'
dir=$1 release=libvpx-1.17.0.tar.gz output=libvpx-1.17.0-test-data.tar.zst
base=https://storage.googleapis.com/downloads.webmproject.org/test_data/libvpx
[[ -f $dir/$output ]] && exit 0
epoch=$(sed -n -E 's/^build architecture="[^"]*" epoch=([0-9]+).*/\1/p' "$here/build.kdl")
[[ -n $epoch ]] || die "$here/build.kdl: no epoch"
umask 022
vectors=$cache/distfiles/libvpx-test-data
mkdir -p -- "$cache/tmp" "$vectors"
work=$(mktemp -d "$cache/tmp/libvpx-test-data.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT

tar -xf "$(recipe_source "$here" "$dir" "$release" "$work")" -C "$work" --strip-components=1 \
    --wildcards '*/test/test-data.mk' '*/test/test-data.sha1'
mkdir -p -- "$work/out/test-data"
awk '/^ifn?eq /{ depth++ } /^endif/{ depth-- } !depth && /^LIBVPX_TEST_DATA-.*\+=/{ print $3 }' \
    "$work/test/test-data.mk" | sort -u | while read -r name; do
    sum=$(awk -v name="*$name" '$2 == name { print $1 }' "$work/test/test-data.sha1")
    [[ -n $sum ]] || die "$name is not in test/test-data.sha1"
    file=$vectors/$name
    if [[ ! -f $file || $(sha1sum < "$file") != "$sum  -" ]]; then
        note "downloading $base/$name"
        curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' \
            -o "$file.part" -- "$base/$name"
        mv -- "$file.part" "$file"
        [[ $(sha1sum < "$file") == "$sum  -" ]] || die "$name does not match test/test-data.sha1"
    fi
    chmod 644 -- "$file"
    ln -- "$file" "$work/out/test-data/$name"
done
tar --sort=name --format=gnu --hard-dereference --mtime="@$epoch" --owner=0 --group=0 --numeric-owner \
    -C "$work/out" -cf "$work/test-data.tar" test-data
zstd -q -19 --no-progress -o "$work/$output" "$work/test-data.tar"
mkdir -p -- "$dir"
mv -- "$work/$output" "$dir/$output"
note "wrote $dir/$output (epoch $epoch)"

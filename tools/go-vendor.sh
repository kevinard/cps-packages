#!/usr/bin/env bash
# Write the vendored modules of a Go source as a source archive, for a
# recipe's sources.sh: `go mod vendor` of the modules its go.mod and go.sum
# name, packed reproducibly like tools/cargo-vendor.sh does for crates. The
# archive holds the module's vendor/ directory; the recipe extracts it in
# the module directory, and `go build` then uses it (-mod=vendor, the
# default when vendor/modules.txt exists).
#
# usage: tools/go-vendor.sh RECIPE_DIR DIR OUTPUT SOURCE [MODULE_DIR]
#
# SOURCE is the recipe's source archive, taken from DIR, the recipe
# directory, or .cache/distfiles, or else downloaded from the recipe's URL.
# MODULE_DIR is the module's directory inside the archive's top-level
# directory, by default the top level itself. OUTPUT ends in .tar.gz or
# .tar.zst and gets the recipe's epoch as the time of every member. Nothing
# is written when DIR already has OUTPUT.
#
# The host needs no Go: without `go` on the PATH (or GO=PATH), the script
# downloads the official Go release pinned below into .cache/go-host.
# Modules come from the Go module proxy and are checked against go.sum and
# the checksum database; they are kept in .cache/go-mod.
set -euo pipefail
# shellcheck source=lib.sh
source "$(dirname -- "$0")/lib.sh"
(($# == 4 || $# == 5)) || die 'usage: tools/go-vendor.sh RECIPE_DIR DIR OUTPUT SOURCE [MODULE_DIR]'
recipe_dir=$1 dir=$2 output=$3 source=$4 module_dir=${5:-.}
recipe=$recipe_dir/build.kdl
[[ -f $dir/$output ]] && exit 0
case $output in
    *.tar.gz | *.tar.zst) ;;
    *) die "$output: the archive must end in .tar.gz or .tar.zst" ;;
esac
epoch=$(sed -n -E 's/^build architecture="[^"]*" epoch=([0-9]+).*/\1/p' "$recipe")
[[ -n $epoch ]] || die "$recipe: no epoch"

# The Go that runs `go mod vendor`. Keep it at least as new as devel/go:
# with GOTOOLCHAIN=local, a module whose go.mod needs a newer Go fails.
host_go_version=1.27.4
declare -A host_go_sha256=(
    [x86_64]=7226736c2339719cda28fbf3a54d71aa63bcefe376e98cef00034268dab24840
    [aarch64]=3392582988a273a87ab5043ee1b2c9c17a2c3c00580bf9326c47a2e0aaaeac92
)
host_go() {
    if [[ -n ${GO:-} ]]; then
        printf '%s\n' "$GO"
        return
    elif command -v go > /dev/null; then
        command -v go
        return
    fi
    local goarch root=$cache/go-host/go$host_go_version
    case $arch in
        x86_64) goarch=amd64 ;;
        aarch64) goarch=arm64 ;;
        *) die "no pinned Go release for $arch; put go on the PATH" ;;
    esac
    if [[ ! -x $root/bin/go ]]; then
        local name=go$host_go_version.linux-$goarch.tar.gz tmp
        mkdir -p -- "$cache/go-host" "$cache/tmp"
        tmp=$(mktemp -d "$cache/tmp/go-host.XXXXXXXX")
        note "downloading https://go.dev/dl/$name"
        curl --fail --silent --show-error --location --proto '=https' --proto-redir '=https' \
            --max-redirs 10 -o "$tmp/$name" -- "https://go.dev/dl/$name"
        [[ $(sha "$tmp/$name") == "${host_go_sha256[$arch]}" ]] || die "$name: SHA-256 mismatch"
        tar -xf "$tmp/$name" -C "$tmp"
        rm -rf -- "$root"
        mv -- "$tmp/go" "$root"
        rm -rf -- "$tmp"
    fi
    printf '%s\n' "$root/bin/go"
}
go=$(host_go)

umask 022
mkdir -p -- "$cache/tmp"
work=$(mktemp -d "$cache/tmp/go-vendor.XXXXXXXX")
trap 'rm -rf -- "$work"' EXIT

archive=$(recipe_source "$recipe_dir" "$dir" "$source" "$work")
mkdir -- "$work/src"
tar -xf "$archive" -C "$work/src"
shopt -s nullglob
roots=("$work"/src/*/)
shopt -u nullglob
((${#roots[@]} == 1)) || die "$source: expected one top-level directory"
module=${roots[0]}$module_dir
[[ -f $module/go.mod ]] || die "$source: no go.mod in $module_dir"
[[ ! -e $module/vendor ]] || die "$source already vendors its modules in $module_dir"
(
    cd -- "$module"
    # -modcacherw keeps .cache/go-mod removable.
    env GOTOOLCHAIN=local GOFLAGS=-modcacherw GOWORK=off \
        GOMODCACHE="$cache/go-mod" GOCACHE="$work/gocache" GOPATH="$work/gopath" \
        "$go" mod vendor
)
[[ -f $module/vendor/modules.txt ]] || die "$source: go mod vendor wrote no vendor/modules.txt"
tar --sort=name --format=gnu --mtime="@$epoch" --owner=0 --group=0 --numeric-owner \
    --mode='u+rw,go+r,go-w' -C "$module" -cf "$work/vendor.tar" vendor
case $output in
    *.tar.gz) gzip -n -9 < "$work/vendor.tar" > "$work/$output" ;;
    *.tar.zst) zstd -q -19 --no-progress -o "$work/$output" "$work/vendor.tar" ;;
esac
mkdir -p -- "$dir"
mv -- "$work/$output" "$dir/$output"
note "wrote $dir/$output (epoch $epoch)" >&2

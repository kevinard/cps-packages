# build/go

- Upstream: none; a metapackage of this tree
- Releases: none; the version changes only with the recipe
- Source: none

The Go toolchain (`devel/go`) on top of `build/base`, whose GCC cgo
needs. The script checks that `go` runs.

Go recipes build offline from a vendored module archive that their
`sources.sh` writes with `tools/go-vendor.sh` (or from the `vendor/`
directory upstream ships), with `GOTOOLCHAIN=local GOPROXY=off
GOFLAGS=-mod=vendor`.

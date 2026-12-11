# devel/go

- Upstream: https://go.dev/ (repository: https://go.googlesource.com/go)
- Releases: https://go.dev/dl/ (`https://go.dev/dl/?mode=json&include=all`)
- Source: go.dev/dl, which redirects to dl.google.com, Go's release
  server. The bootstrap tarball `go1.4-bootstrap-20171003.tar.gz` is on
  dl.google.com only.
- Book: https://www.linuxfromscratch.org/blfs/view/systemd/general/go.html (BLFS bootstraps from a binary release)
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/go

## Build

The tree has no Go and GCC's gccgo is not built, so the recipe bootstraps
from source, following https://go.dev/doc/install/source#bootstrapFromSource:

1. Go 1.4, the last release written in C, built by GCC with
   `CGO_ENABLED=0`. `CC="gcc -std=gnu89"`: Go 1.4's `cmd/dist` defines
   `typedef int bool`, an error under GCC 15+'s default C23.
2. Go 1.17.13, 1.20.14, 1.22.12 and 1.24.13, each built by the one before
   with `CGO_ENABLED=0`. Go 1.N needs the final point release of Go
   1.(N-2, rounded down to even) since 1.22; 1.20 needs 1.17.13 and 1.17
   accepts 1.4. Each intermediate tree is deleted once the next is built.
3. Go 1.27.4 by 1.24.13, with cgo enabled.

The layout is Arch's: `GOROOT` is `/usr/lib/go` (bin, pkg/tool, src, lib,
misc, api, `VERSION`, `go.env`), and `/usr/bin/go` and `/usr/bin/gofmt`
link into it; `go` finds `GOROOT` from its resolved executable path.
`pkg/obj` (the build cache) is dropped, and `test/` (the compiler's own
regression tests) is not installed. `go.env` keeps upstream's defaults
(`GOPROXY=https://proxy.golang.org,direct`, `GOTOOLCHAIN=auto`); recipes
set `GOTOOLCHAIN=local` and `GOPROXY=off` themselves.

`strip #false`, as Arch's `!strip`: `src/` holds prebuilt ELF test
objects (`debug/elf/testdata`, `cmd/link` testdata) that stripping would
change, and Go's own binaries carry a Go build ID, not the GNU build ID
that CPS's stripper needs.

The test suite sees all upstream fixtures. Installation leaves out the
dynamic i386 and RISC-V executables and the libtiff shared object in
`debug/elf/testdata`. Otherwise CPS would require foreign libc packages
and advertise the test object as a provider of libtiff's SONAME.

The package requires `devel/gcc`: cgo, the race detector and
`-linkmode=external` run `cc`.

## Tests

`run.bash --no-rebuild` runs the standard library, command and cgo test
suites with the new toolchain (`go tool dist test`), with
`GO_TEST_TIMEOUT_SCALE=4` for the shared build slots. The sandbox allows
loopback `inet`/`inet6` sockets for the `net`, `net/http` and `os/exec`
tests; tests that need the internet skip themselves.

Skipped, with a `t.Skip` the script adds and then removes again, so the
installed sources are upstream's:

- `net`: `TestCgoLookupPort` and `TestCgoLookupPortWithCancel` look up
  the `smtp` port, and the sandbox has no `/etc/services`.
- `net`: `TestInterfaces`, `TestInterfaceAddrs`,
  `TestInterfaceUnicastAddrs` and `TestInterfaceMulticastAddrs` need
  netlink route sockets, which the sandbox denies.
- `os`: `TestRootChown` and `TestRootLchown` chown to group 65534, which
  is not mapped in the sandbox's user namespace.
- `syscall`: `TestCloneNEWUSERAndRemap`,
  `TestEmptyCredGroupsDisableSetgroups`, `TestGroupCleanupUserNamespace`,
  `TestUnshareUidGidMapping`, `TestPidFDWithUserNS` and
  `TestAmbientCapsUserns` create nested user namespaces, which the sandbox
  refuses (ENOSPC).

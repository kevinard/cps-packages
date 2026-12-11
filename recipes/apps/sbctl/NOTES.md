# apps/sbctl

- Upstream: https://github.com/Foxboron/sbctl
- Releases: https://github.com/Foxboron/sbctl/releases
- Source: GitHub's archive of the `0.18` tag. Upstream's signed release archive adds only a `VERSION` file.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/sbctl

## Build

The man page build reads the DocBook catalogs directly because the
toolchain does not run the catalog trigger.

The modules come from `sbctl-0.18-vendor.tar.gz`, which `sources.sh` writes with `tools/go-vendor.sh`. The Makefile's targets are phony, so `make install` would rebuild with its own `-ldflags` and drop `-linkmode=external` (External linking (`-linkmode=external`, as Arch builds) gives the binary the GNU build ID that CPS's stripper needs.); the script builds with the Makefile's version flag and installs what `make install` installs. The man pages come from `make man` (`a2x`: `devel/asciidoc`, `devel/libxslt-tools`, DocBook). piv-go links `library/pcsclite` through cgo for YubiKey keys. The kernel-install and installkernel hooks sign kernels as they are installed; Arch's pacman and mkinitcpio hooks are left out.

## Tests

`go test ./...` runs the unit tests except `TestSetupTPMKeys`, whose
TPM simulator C headers are missing from Go's vendored modules.
The integration tests (`tests/`, the `integration` tag) boot a VM and
are outside this suite.

## License

sbctl is MIT. The binary links the vendored modules and the Go standard library statically: the script installs the modules' license files under `usr/share/licenses/sbctl/vendor/`, and the expression is the AND of their licenses and Go's BSD-3-Clause. The vendored `src.elv.sh` persistent package is EPL-1.0.

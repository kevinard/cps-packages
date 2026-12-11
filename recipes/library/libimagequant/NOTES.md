# library/libimagequant

- Upstream: https://github.com/ImageOptim/libimagequant
- Releases: https://github.com/ImageOptim/libimagequant/tags
- Source: GitHub's archive of the `4.4.1` tag.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libimagequant

## Build

The C library is `imagequant-sys`, built with `cargo cinstall` as Arch
does (`libimagequant.so.0`, `libimagequant.h`, `imagequant.pc`); the
static archive is removed.

Upstream commits no `Cargo.lock` and Arch resolves the crates at build
time. `libimagequant-4.4.1-Cargo.lock` was generated once with
`cargo generate-lockfile` in the release tree (December 2026) and is
checked in; `sources.sh` vendors the crates it names. Regenerate it when
moving to a new release.

## Tests

`cargo ctest` builds the C library and runs upstream's C test program
against it, as Arch does.

## License

GPL-3.0-or-later (upstream also sells a commercial license). The library
links the vendored crates statically, so the script installs their
license files under `usr/share/licenses/libimagequant/vendor/`.

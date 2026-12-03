# devel/pkgconf

- Upstream: https://github.com/pkgconf/pkgconf
- Releases: https://distfiles.ariadne.space/pkgconf/
- Source: distfiles.ariadne.space, the pkgconf maintainer's own server.
- Book: LFS 13.1-systemd, section 8.21 (`docs/lfs-packages.tsv`)

## Build

pkgconf is part of `build/base`, so it requests `build/base`, Meson,
Ninja and Python with `bootstrap=#true` (`docs/bootstrap.md`).

The recipe publishes `library/pkgconf` (`libpkgconf` and its headers)
and `devel/pkgconf` (the programs, the `pkg-config` link and the data
under `/usr/share`). As LFS does, `pkg-config` and its man page are links
to `pkgconf`.

## Tests

`ninja test` runs the upstream suite. A `sed` removes the
`test_api_util_exe` test from `meson.build`; the reason is not recorded.

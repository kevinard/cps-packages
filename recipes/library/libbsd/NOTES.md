# library/libbsd

- Upstream: https://libbsd.freedesktop.org/ (repository: https://gitlab.freedesktop.org/libbsd/libbsd)
- Releases: https://libbsd.freedesktop.org/releases/
- Source: upstream's release directory. Arch builds from the signed git
  tag; the release tarball has the same content with `configure` generated.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libbsd

## Build

As Arch: the static `libbsd.a` is removed but `libbsd-ctor.a` stays, since
`libbsd-overlay.pc` links it. `explicit_bzero.3` is removed because
`system/man-pages` ships the glibc page.

## Tests

`make check`.

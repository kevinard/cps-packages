# library/libass

- Upstream: https://github.com/libass/libass
- Releases: https://github.com/libass/libass/releases
- Source: the GitHub release tarball, which has a generated `configure`
  (Arch runs `autogen.sh` on the git tag).
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libass

## Build

Arch's options: fontconfig as the font provider, libunibreak for line
breaking, the NASM assembly, and `--disable-static`.

## Tests

`make check` runs `checkasm`, which compares every assembly routine the
build machine's CPU supports with its C version. The regression and fuzz
suites (`--enable-compare`, `--enable-fuzz`) need the separate
libass-tests sample repository and are not run.

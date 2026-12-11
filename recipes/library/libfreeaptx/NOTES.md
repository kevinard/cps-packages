# library/libfreeaptx

- Upstream: https://github.com/regularhunter/libfreeaptx
- Releases: https://github.com/regularhunter/libfreeaptx/tags
- Source: GitHub's archive of the release tag (upstream publishes no
  release tarballs).
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libfreeaptx

## Build

Plain Makefile. `LDFLAGS` is cleared because upstream links with `-s`,
which would leave CPS no debug information to split. The library goes to
`library/libfreeaptx`, `freeaptxenc` and `freeaptxdec` to
`apps/libfreeaptx-tools`.

## Tests

Upstream has no test suite.

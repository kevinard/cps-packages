# library/liblc3

- Upstream: https://github.com/google/liblc3
- Releases: https://github.com/google/liblc3/tags
- Source: GitHub's archive of the release tag (upstream publishes no
  release tarballs).
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/liblc3

## Build

`-Dtools=true` as Arch; the tools go to `apps/liblc3-tools`. The Python
binding (`-Dpython=true` in Arch) is left out: nothing in the tree uses it.

## Tests

The Meson build defines no tests. The `test/` directory is a Makefile
suite comparing against a Python reference implementation that needs
NumPy and SciPy, which the tree does not have.

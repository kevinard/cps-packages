# library/snappy

- Upstream: https://github.com/google/snappy
- Releases: https://github.com/google/snappy/releases
- Source: GitHub's archive of the `1.3.1` tag (upstream publishes no
  other tarball).
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/snappy

## Patches

All three are Arch's, regenerated against 1.3.1 so they apply without
fuzz; none is upstream.

- `0001-pkg-config-file.patch`: adds `snappy.pc.in` and installs
  `snappy.pc`, which FFmpeg's configure looks for (Arch FS#71246).
- `0002-system-gtest.patch`: the tests use `devel/googletest` instead of
  the `third_party/googletest` submodule, which the tag archive lacks.
- `0003-reenable-rtti.patch`: stops adding `-fno-rtti`.

## Build

Arch's options: a shared library, C++23, no benchmarks (they need Google
Benchmark, not in the tree).

## Tests

`ctest` runs `snappy_unittest`. Nothing is skipped.

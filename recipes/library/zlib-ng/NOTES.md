# library/zlib-ng

- Upstream: https://github.com/zlib-ng/zlib-ng
- Releases: https://github.com/zlib-ng/zlib-ng/releases
- Source: GitHub's archive of the release tag. The releases attach only
  Windows builds, and upstream's README points to the tag archives.

## Build

One recipe, two CMake builds, two packages (#15):

- `library/zlib-ng`: the native API (`libz-ng.so.2`, `zlib-ng.h`,
  `zlib-ng.pc`, `zng_` symbols). It coexists with `library/zlib`.
- `library/zlib-ng-compat`: `ZLIB_COMPAT=ON`, a `libz.so.1` with zlib's
  API and symbol versions. It ships the same paths as `library/zlib` and
  declares `exclude "library/zlib"`, so an image installs it only when it
  asks for it. `library/zlib` stays the default: consumers depend on the
  generated `cap/elf/x86_64/libz.so.1` capabilities, and CPS prefers
  installed providers, then the lower package name. Toolchains keep
  requesting `library/zlib`.

zlib-ng's compat mode implements zlib 1.3.1's API, and its version script
stops at `ZLIB_1.2.12`. zlib 1.4 adds `ZLIB_1.3.1.2` (`deflateUsed`) and
`ZLIB_1.3.2` (`compress_z` and the other `_z` functions). In the
generated manifests of the stage 2 repository (December 2026), only
`library/zlib` itself names those versions, as provides; no package
requires them, so the swap resolves. A package that starts calling the
1.4 functions would pin `library/zlib` through its generated dependency.

`WITH_NEW_STRATEGIES` keeps upstream's default, on, as Arch and CachyOS
do: `deflate_quick` at level 1 and `deflate_medium` at levels 3 to 6 are
faster but produce different (and at level 1 larger) output than classic
zlib. Fedora turns it off because its compat library is the system zlib
and some test suites compare compressed bytes. Here the compat package is
opt-in, so the faster default stays.

`CMAKE_BUILD_TYPE=None` keeps CMake from adding `-O3` to the tree's flags.
Runtime CPU detection (upstream's default) picks the SSE, AVX2 and
AVX-512 code paths on the running machine, so the `x86-64` baseline in
`CFLAGS` does not limit them. The static libraries are built because the
tests link them, and are discarded.

## Tests

`ctest` runs in both builds, including `gtest_zlib` against
`devel/googletest`.

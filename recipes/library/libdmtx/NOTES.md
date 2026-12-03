# library/libdmtx

- Upstream: https://github.com/dmtx/libdmtx
- Releases: https://github.com/dmtx/libdmtx/tags
- Source: GitHub's archive of the `v0.7.8` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/kde/libdmtx.html

## Build

The recipe builds with CMake. The script:

- Raises the `CMakeLists.txt` version from 3.5 to 3.10 with `sed`; the
  reason is not recorded.
- Adds the `sys/time.h` and `gettimeofday` checks that the release's
  Autoconf build does. Without them `dmtxTimeAdd` falls back to
  one-second clock precision. The edit is a small Python script, hence
  `devel/python` in the toolchain.
- Builds `dmtx_shared` before everything else: the tests link `-ldmtx`
  without depending on the library target, so a parallel `make` could
  link them first.
- Makes every installed directory mode 755; the reason is not recorded.

The static archive CMake installs goes in the `devel` facet.

## Tests

`ctest` runs every test. canopa-linux's test-source guard and CTest
result review scripts were removed.

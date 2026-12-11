# library/aom

- Upstream: https://aomedia.googlesource.com/aom/
- Releases: https://storage.googleapis.com/aom-releases/
- Source: AOMedia's release bucket, as Arch.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/aom

## Build

CMake Release with shared libraries, as Arch does; `aom_install.cmake`
is edited so only the shared library is installed. No Doxygen docs (the
tree has no Doxygen; Arch ships them in `aom-docs`). Perl runs the RTCD
generator. The recipe publishes `library/aom` and `apps/aom` (`aomenc`,
`aomdec`).

## Tests

Arch builds without tests. The recipe builds `test_libaom` and runs it in
`CPS_BUILD_JOBS` gtest shards, with two exclusions:

- the test-data corpus is 3.7 GB (339 files in
  `test/test_data_util.cmake`), so it is not downloaded, and every suite
  named in a test source that opens a test file (`I420VideoSource` and
  other file-backed sources,
  `GetDataPath`, test vectors) is filtered out. The filter is computed
  from the sources in the script, so it follows new releases.
- the `*Large*` tests, which upstream's own quick runs leave out; they
  take hours.

What runs is the DSP, transform, entropy and encoder API tests on
synthetic input.

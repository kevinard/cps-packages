# library/abseil-cpp

- Upstream: https://abseil.io/ (repository: https://github.com/abseil/abseil-cpp)
- Releases: https://github.com/abseil/abseil-cpp/releases
- Source: the project's GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/abseil-cpp.html#abseil-cpp

## Patches

- `0001-install-test-helpers-only-on-request.patch`: with the suite
  enabled, `absl_cc_library` also installs the test-only libraries
  (`scoped_mock_log`, the container and hash test helpers, ...) and
  their `.pc` files, which would add libraries linking GoogleTest to
  the package. The patch installs them only with
  `ABSL_BUILD_TEST_HELPERS`, so the installed files are the same as
  without the suite. Not upstream.

## Build

Shared libraries (`BUILD_SHARED_LIBS=ON`) with `ABSL_PROPAGATE_CXX_STD`,
as the book does.

## Tests

`ABSL_BUILD_TESTING=ON` builds the suite against the packaged
GoogleTest (`devel/googletest`; `ABSL_USE_EXTERNAL_GOOGLETEST` and
`ABSL_FIND_GOOGLETEST` make CMake find it instead of downloading it),
and CTest runs it. The time zone tests load zones from
`/usr/share/zoneinfo`, so the toolchain requests `system/tzdata`. The
book does not enable the suite.

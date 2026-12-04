# library/highway

- Upstream: https://github.com/google/highway
- Releases: https://github.com/google/highway/tags
- Source: GitHub's archive of the `1.4.0` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/highway.html#highway

## Tests

`BUILD_TESTING=ON` with `HWY_SYSTEM_GTEST=ON` builds the suite against
the packaged GoogleTest (`devel/googletest`) instead of downloading it,
and CTest runs it for every SIMD target the build machine supports. The
book turns the tests off. `libhwy_test` and `libhwy-test.pc` are
installed either way (`HWY_ENABLE_TESTS` defaults to on).

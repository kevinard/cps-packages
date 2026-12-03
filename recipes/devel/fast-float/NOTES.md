# devel/fast-float

- Upstream: https://github.com/fastfloat/fast_float
- Releases: https://github.com/fastfloat/fast_float/tags
- Sources:
  - GitHub's archive of the `v8.4.0` tag.
  - `lemire/doctest` at commit `dfb11445b941` and
    `fastfloat/supplemental_test_files` at commit `088643e8d501`, GitHub
    commit archives of the test dependencies that the CMake build
    otherwise downloads with FetchContent.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/fast_float.html#fast_float

## Build

Header-only. The headers and CMake exports are installed from a plain
configure first; the tree is then reconfigured with `FASTFLOAT_TEST=ON`
for the tests, so the test options never affect what is installed.

The toolchain requests `devel/git`; the reason is not recorded.

## Tests

The upstream suite runs. `FETCHCONTENT_SOURCE_DIR_*` points FetchContent
at the unpacked test sources and `FETCHCONTENT_FULLY_DISCONNECTED=ON`
keeps it offline.

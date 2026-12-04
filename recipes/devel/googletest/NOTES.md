# devel/googletest

- Upstream: https://github.com/google/googletest
- Releases: https://github.com/google/googletest/releases
- Source: the GitHub release asset.

Written for this tree as a test dependency of `library/abseil-cpp`,
`library/highway` and `devel/svgpp`; no book page.

## Build

GoogleTest and GoogleMock build as shared libraries
(`BUILD_SHARED_LIBS=ON`), as Arch and Fedora build them. Upstream
defaults to static libraries, but those are not position-independent,
and `library/abseil-cpp` links its shared test helper libraries against
GoogleTest; a static copy in each of them would also duplicate
GoogleTest's global test registry. Revision 1.18.0-1 was static. CMake
installs the headers, the libraries, the CMake package files and the
`.pc` files. `CMAKE_INSTALL_LIBDIR=lib` keeps them out of `lib64`.

## Tests

`gtest_build_tests` and `gmock_build_tests` build both suites, and
CTest runs them, including the Python-driven tests (`devel/python`).

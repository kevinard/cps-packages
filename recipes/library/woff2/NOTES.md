# library/woff2

- Upstream: https://github.com/google/woff2
- Releases: https://github.com/google/woff2/tags
- Source: GitHub's archive of the `v1.0.2` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/woff2.html#woff2

## Build

As the book does, a `sed` adds `#include <cstdint>` to
`src/woff2_out.cc`, and
`CMAKE_POLICY_VERSION_MINIMUM=3.5` lets CMake 4 configure the project.
`CMAKE_SKIP_INSTALL_RPATH=ON` leaves the rpath out of the installed
libraries.

## Tests

None: the book states that WOFF2 has no test suite. canopa-linux checked
compression and decompression by hand; those checks are not part of this
recipe.

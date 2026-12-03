# library/uchardet

- Upstream: https://www.freedesktop.org/wiki/Software/uchardet/
- Releases: https://www.freedesktop.org/software/uchardet/releases/
- Source: freedesktop.org's release directory.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/uchardet.html#uchardet

The recipe publishes `library/uchardet` and `apps/uchardet` (the
`uchardet` tool).

## Build

`CMAKE_POLICY_VERSION_MINIMUM=3.5` lets CMake 4 configure the project,
whose `cmake_minimum_required` is older than CMake 4 accepts.
`BUILD_STATIC=OFF` leaves out the static library.

## Tests

`make test` runs the upstream suite.

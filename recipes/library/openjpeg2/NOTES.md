# library/openjpeg2

- Upstream: https://www.openjpeg.org/ (repository: https://github.com/uclouvain/openjpeg)
- Releases: https://github.com/uclouvain/openjpeg/releases
- Source: GitHub's tag archive (the release assets are binaries only).
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/openjpeg2

## Build

The bundled `thirdparty/` libraries are deleted, as Arch does, so the codec
links the system zlib, libpng, libtiff and lcms2. No static library and
no Doxygen docs or man pages (both come with `BUILD_DOC`). The recipe publishes `library/openjpeg2` (`libopenjp2`,
headers, CMake config) and `apps/openjpeg2` (`opj_compress`,
`opj_decompress`, `opj_dump`).

## Tests

`BUILD_TESTING` and `BUILD_UNIT_TESTS` are on and `ctest` runs the
self-contained tests: tile encoder and decoder, random tile access, decode
area and the unit tests. The conformance (`ETS-*`) and non-regression
(`NR-*`) tests and `testjp2` need the separate openjpeg-data repository (several hundred
MB) and are excluded.

# library/svt-av1

- Upstream: https://gitlab.com/AOMediaCodec/SVT-AV1
- Releases: https://gitlab.com/AOMediaCodec/SVT-AV1/-/releases
- Source: GitLab's archive of the `v4.3.0` tag.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/svt-av1

## Build

As Arch: shared library, `NATIVE=OFF`, and the line forcing
`CMAKE_BUILD_TYPE` removed so Release comes from the command line. The
recipe publishes `library/svt-av1` (`libSvtAv1Enc`) and `apps/svt-av1`
(`SvtAv1EncApp`).

## Tests

Arch runs none. `BUILD_TESTING` compiles the library differently (it
keeps the C reference paths the tests compare against), so the script
builds the tests in a second tree and installs from the first. It runs
`SvtAv1UnitTests` and `SvtAv1ApiTests` in `CPS_BUILD_JOBS` gtest shards
from an output directory separate from the installed build,
without the `*Speed*` tests, which are benchmarks. `SvtAv1E2ETests` is not
configured. It needs downloaded test streams and an AOM git checkout.

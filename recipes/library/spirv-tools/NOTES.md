# library/spirv-tools

- Upstream: https://github.com/KhronosGroup/SPIRV-Tools
- Releases: https://github.com/KhronosGroup/SPIRV-Tools/tags (the
  `vulkan-sdk-*` tags)
- Source: GitHub's archive of the `vulkan-sdk-1.4.363.0` tag (codeload
  endpoint).
- Source: GitHub archives of pinned commits of googletest, effcee, re2
  and abseil-cpp, for the test suite.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/spirv-tools.html#spirv-tools.
  The version follows the BLFS development book (r13.1-712); see
  `docs/blfs-migration.md`.

The recipe publishes `library/spirv-tools` (the shared libraries and
headers) and `devel/spirv-tools` (the `spirv-*` tools).

## Build

The test dependencies are unpacked into `external/`, where the CMake
build finds them. SPIRV-Headers comes from `devel/spirv-headers`
(`-D SPIRV-Headers_SOURCE_DIR=/usr`). `SPIRV_WERROR=OFF` keeps compiler
warnings from failing the build, and only shared libraries are built.

## Tests

`ninja test` runs the upstream suite with `CTEST_PARALLEL_LEVEL=2`. Before
it runs, the script checks that CTest declares the full C++ suite
(`spirv_unit_tests` and the optimizer tests), not only the four smoke
tests that are always enabled, so a missing test dependency cannot pass
silently. `ulimit -c 0` stops crashing tests from writing core files.

## License

Apache-2.0. The bundled effcee, RE2, Abseil and GoogleTest sources are
used only by the test suite.

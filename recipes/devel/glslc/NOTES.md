# devel/glslc

- Upstream: https://github.com/google/shaderc
- Releases: https://github.com/google/shaderc/tags
- Sources:
  - GitHub's archive of the shaderc `v2026.4` tag.
  - GitHub commit archives of abseil-cpp, effcee, glslang, googletest,
    re2, SPIRV-Headers and SPIRV-Tools, unpacked into `third_party/` for
    the test build only.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/glslc.html#glslc

canopa-linux had not finished this package, so it had no published build
to take library dependencies from (`docs/blfs-migration.md`).

## Build

The script builds shaderc twice:

- `system-linked`, the book's build: the `sed`s drop the `third_party`
  directory and the build-version generator, point the SPIR-V includes at
  `glslang/`, and write `build-version.inc` by hand, so `glslc` links the
  tree's glslang and SPIRV-Tools. Only `glslc` is built and installed.
- `original`, upstream's unmodified configuration with its pinned
  `third_party` sources, built only to run the test suite. Nothing from it
  is installed.

## Tests

`ctest` runs the whole suite of the `original` build, with
`--no-tests=error` so an empty suite fails too. canopa-linux also
compared the declared tests with a JUnit report; CTest's exit status
already covers that, so the check is gone.

The book runs no tests for the system-linked build.

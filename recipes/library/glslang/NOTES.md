# library/glslang

- Upstream: https://github.com/KhronosGroup/glslang
- Releases: https://github.com/KhronosGroup/glslang/tags
- Sources:
  - GitHub's archive of the `16.6.0` tag.
  - GoogleTest at commit `f8d7d77c0693`, a GitHub commit archive unpacked
    into `External/googletest` for the tests (the version upstream's
    `known_good.json` names, per the script comment).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/glslang.html#glslang

## Build

As the book does, glslang builds shared libraries against the tree's
SPIRV-Tools (`ALLOW_EXTERNAL_SPIRV_TOOLS=ON`). The recipe publishes
`library/glslang` (the libraries, headers and CMake files) and
`devel/glslang` (`glslang` and the other tools).

The license files are installed directly; canopa-linux copied them with a
helper that read a review file from its VM.

## Tests

`ninja test` runs the upstream suite with `GLSLANG_TESTS=ON`.

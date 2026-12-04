# devel/catch2

- Upstream: https://github.com/catchorg/Catch2
- Releases: https://github.com/catchorg/Catch2/releases
- Source: GitHub's archive of the `v3.16.1` tag; the release assets are
  only the amalgamated single-file sources.

Written for this tree as a test dependency of `library/graphviz`, whose
C++ tests link `Catch2::Catch2WithMain`; no book page.

## Build

`libCatch2.a` and `libCatch2Main.a` are static, upstream's default.
CMake also installs the headers, the CMake package files and helper
scripts, the `.pc` files, the documentation and the debugger helpers.
`CMAKE_INSTALL_LIBDIR=lib` keeps them out of `lib64`.

## Tests

`CATCH_DEVELOPMENT_BUILD=ON` builds the SelfTest suite and CTest runs
it, including the approval tests that compare reporter output with
upstream's baselines (`devel/python`). `CATCH_ENABLE_WERROR=OFF`: the
development build otherwise adds `-Werror`, which fails on warnings
from compilers newer than upstream's CI.

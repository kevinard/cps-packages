# library/zimg

- Upstream: https://github.com/sekrit-twc/zimg
- Releases: https://github.com/sekrit-twc/zimg/tags (`release-X.Y.Z`)
- Source: GitHub's archive of the `release-3.0.6` tag, and GitHub's
  archive of the googletest commit the `test/extra/googletest` submodule
  names (the tag archive leaves submodules out).
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/zimg

## Build

`./autogen.sh && ./configure --enable-x86simd --disable-static`, as Arch
does.

## Tests

Arch runs none. `--enable-unit-test` changes how the library is built
("may result in slower code"), so the script runs `make check` in a
second copy of the tree configured with it, with the googletest submodule
unpacked into it. CMake 4 needs a policy version of at least 3.5 to
configure that googletest version, whose death-test implementation also
needs an explicit include for `uintptr_t` and an initialized stack probe
variable with GCC 16. The installed library comes from the first build.

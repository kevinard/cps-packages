# library/vid.stab

- Upstream: https://github.com/georgmartius/vid.stab
- Releases: https://github.com/georgmartius/vid.stab/tags
- Source: GitHub's archive of the `v1.1.2` tag.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/vid.stab

## Build

CMake as Arch does, with `CMAKE_POLICY_VERSION_MINIMUM=3.5` because the
project still declares CMake 2.8 and CMake 4 refuses that. Used by
FFmpeg's `vidstabdetect` and `vidstabtransform` filters.

## Tests

None run. `tests/` is a separate CMake project that is not wired into the
main build and does not build from the release (its `CMakeLists.txt`
names `testutils.c`, which the tree does not have). Arch runs none either.

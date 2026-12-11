# library/libebur128

- Upstream: https://github.com/jiixyj/libebur128
- Releases: https://github.com/jiixyj/libebur128/tags
- Source: GitHub's archive of the release tag.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libebur128

## Build

Shared library only. `CMAKE_POLICY_VERSION_MINIMUM=3.5` lets CMake 4
configure the old `cmake_minimum_required`, as Arch does.

## Tests

The CMake build defines no tests; `test/` needs the EBU reference WAV
files, which are not distributed.

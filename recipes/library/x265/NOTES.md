# library/x265

- Upstream: https://bitbucket.org/multicoreware/x265_git (mirrored at
  https://github.com/Multicorewareinc/x265)
- Releases: https://github.com/Multicorewareinc/x265/tags
- Source: GitHub's archive of the `4.3` tag, which Arch uses too. It has
  `x265Version.txt`, so the version is right without git. Bitbucket has
  no 4.3 download.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/x265

## Build

The bundled HDR10 JSON parser includes `<cstdint>` explicitly for GCC 16.

As Arch: the 10 and 12-bit encoders are built as static libraries and
linked into the 8-bit shared library, so `libx265` encodes all three
depths; HDR10+ on. `ENABLE_LIBNUMA=OFF`, as Arch's clean-chroot build
ends up. Arch's GCC 15 patch is not applied: 4.3 builds with the tree's
GCC as is. The static `libx265.a` is removed. The recipe publishes
`library/x265` and `apps/x265`.

## Tests

Run `TestBench` from the combined build to check its assembly primitives
against the C implementations. Standalone TestBench executables cannot
link against the private 10- and 12-bit libraries with their C API hidden.

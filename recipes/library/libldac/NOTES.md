# library/libldac

- Upstream: https://github.com/EHfive/ldacBT (build wrapper around AOSP's
  https://android.googlesource.com/platform/external/libldac)
- Releases: https://github.com/EHfive/ldacBT/releases
- Source: the release asset `ldacBT-VERSION.tar.gz`, which bundles the AOSP
  libldac submodule (Arch clones both repositories instead). The archive has
  no top-level directory.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libldac

## Build

CMake with `LDAC_SOFT_FLOAT=OFF`, as Arch does. Installs
`libldacBT_enc` and `libldacBT_abr`, headers under `/usr/include/ldac`,
and their pkg-config files.

## Tests

Upstream has no test suite.

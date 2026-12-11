# library/oniguruma

- Upstream: https://github.com/kkos/oniguruma
- Releases: https://github.com/kkos/oniguruma/releases
- Source: the release asset of the `v6.9.10` tag.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/oniguruma

## Build

Configured as Arch does, with the POSIX API kept binary compatible.
`onig-config` is a build-time helper and goes in the `devel` facet.

## Tests

`make all-test` runs the regex test programs (`make check` is the same
set without the POSIX and Unicode cases).

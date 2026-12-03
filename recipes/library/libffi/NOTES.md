# library/libffi

- Upstream: https://sourceware.org/libffi/ and https://github.com/libffi/libffi
- Releases: https://github.com/libffi/libffi/releases
- Source: the GitHub release asset.
- Book: LFS 13.1-systemd, section 8.51 (`docs/lfs-packages.tsv`)

## Build

`--with-gcc-arch=x86-64` builds for the generic x86-64 baseline. LFS uses
`native`, which would tie the library to the build machine's CPU.

## Tests

`make check` runs the DejaGnu suite, so the toolchain requests
`devel/dejagnu` and `devel/expect`.

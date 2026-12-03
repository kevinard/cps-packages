# devel/gcc

- Upstream: https://gcc.gnu.org/
- Releases: https://ftp.gnu.org/gnu/gcc/
- Source: ftp.gnu.org.
- Book: LFS 13.1-systemd, section 8.32 (`docs/lfs-packages.tsv`)

## Build

GCC is part of the compiler loop (`docs/bootstrap.md`): it requests
`build/base`, `devel/dejagnu`, `devel/m4` and `devel/perl` with
`bootstrap=#true`, so stage 1 builds it with the seed's compiler.

As LFS does, the `t-linux64` edit puts 64-bit libraries in `lib`, the
build is C and C++ only without multilib or a three-stage bootstrap,
defaults to PIE and SSP, and uses the system zlib. The recipe adds
`--enable-linker-build-id` and `--enable-targets=all`; the reason for
those two is not recorded. After the install it adds LFS's links (`cc`,
`cc.1`, `/usr/lib/cpp`, the LTO plugin in `/usr/lib/bfd-plugins`) and
moves the gdb auto-load scripts to `/usr/share/gdb/auto-load`.

The recipe publishes `devel/gcc` (the compilers, their private files,
headers and LTO plugin) and `system/gcc-libs` (the runtime libraries in
`/usr/lib`, such as `libgcc_s` and `libstdc++`, with `COPYING.RUNTIME`).
`devel/gcc` requires the `system/gcc-libs` of its own version.

## Tests

By default the installed compiler builds and runs a C and a C++ program
with `-flto`. The DejaGnu suite runs only with the `FULL_TESTS=1` option
(`docs/lfs-migration.md`).

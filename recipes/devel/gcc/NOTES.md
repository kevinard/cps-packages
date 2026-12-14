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
build is C and C++ only without multilib, defaults to PIE and SSP, and
uses the system zlib. After the install it adds LFS's links (`cc`,
`cc.1`, `/usr/lib/cpp`, the LTO plugin in `/usr/lib/bfd-plugins`) and
moves the gdb auto-load scripts to `/usr/share/gdb/auto-load`.

Unlike LFS, GCC builds with a full three-stage bootstrap, as Arch,
Fedora, Ubuntu and CachyOS do (issue #28). The toolchain's compiler
builds stage 1 only; stage 1 builds stage 2, stage 2 builds stage 3, and
the build fails unless the objects of stages 2 and 3 compare equal, so a
miscompiling compiler cannot ship and the shipped compiler never depends
on which GCC the toolchain had. `BOOT_CFLAGS` and `BOOT_LDFLAGS` carry
the recipe's flags into stages 2 and 3.

The bootstrap is plain, without LTO. `--with-build-config=bootstrap-lto`
(Arch's choice) failed the stage 2/3 comparison twice on 16.2.0 with
"Bootstrap comparison failure! gcc/i386-expand.o differs", the second
time with stage 2 also built with `-fchecking=1` (Gentoo bug 954406 saw
the same class of failure on 15.1 and worked around it that way). Retry
bootstrap-lto, which makes the compiler itself faster, on the next GCC
release.

- `--enable-cet` builds the target libraries with `-fcf-protection`, and
  `--enable-plugin` installs the plugin headers, as on Arch, Fedora and
  Ubuntu.
- `--enable-linker-build-id` passes `--build-id` to every link, so every
  object the compiler links carries a GNU build ID, which debug symbol
  facets and debuginfod index by.
- `--enable-targets=all` was dropped in 16.2.0-4: GCC's install manual
  says it only affects 32-bit x86, SPARC, PowerPC, MIPS and s390 Linux
  targets, so it did nothing on `x86_64-linux`.
- The script sets its own `CFLAGS`, `CXXFLAGS` and `LDFLAGS`, replacing
  build/sandbox's defaults: the target libraries (`libgcc`, `libstdc++`)
  must not be slim LTO objects, and the bootstrap adds LTO where it
  belongs.

The recipe publishes `devel/gcc` (the compilers, their private files,
headers and LTO plugin) and `system/gcc-libs` (the runtime libraries in
`/usr/lib`, such as `libgcc_s` and `libstdc++`, with `COPYING.RUNTIME`).
`devel/gcc` requires the `system/gcc-libs` of its own version.

## Tests

By default the installed compiler builds and runs a C and a C++ program
with `-flto`. The DejaGnu suite runs only with the `FULL_TESTS=1` option
(`docs/lfs-migration.md`).

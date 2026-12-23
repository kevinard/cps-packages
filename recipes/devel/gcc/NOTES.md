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

Unlike LFS, GCC builds with a profiled bootstrap (`make
profiledbootstrap`), as Fedora, Ubuntu and CachyOS do (issue #28). The
toolchain's compiler builds stage 1 only, so the shipped compiler never
depends on which GCC the toolchain had. Stage 1 builds an instrumented
compiler (stageprofile); it trains the profile by building the next
compiler (stagetrain), which builds the shipped one (stagefeedback) with
the profile. `BOOT_CFLAGS` and `BOOT_LDFLAGS` carry the recipe's flags
into the later stages.

- The profiled compiler is faster: against 16.2.0-4's plain bootstrap
  (CPU time, best of 3), SQLite's amalgamation compiled in 24.98 s
  instead of 27.38 s at `-O2` (-9%) and in 3.23 s instead of 4.04 s at
  `-O0` (-20%), and a template-heavy C++23 file in 6.62 s instead of
  7.17 s (-8%). Two runs on a loaded machine gave 2 to 13%. The build
  takes about 5.4 hours instead of 2 on the worker.
- Unlike `make bootstrap`, the profiled bootstrap compares no stages, so
  it does not catch a compiler that miscompiles itself (16.2.0-4's plain
  bootstrap compared stages 2 and 3 equal). The installed compiler's
  `-flto` test and the DejaGnu suite (`FULL_TESTS=1`) remain; the
  experiment's `execute.exp` run had 24,642 expected passes and no
  failures.
- GCC hashes pointers, so the training's counts depend on addresses. The
  build runs without address space randomization (`ADDR_NO_RANDOMIZE`,
  set by `personality` through Perl, as the toolchain has no `setarch`),
  and two builds then installed identical files (901 of 901).

The bootstrap is without LTO. `--with-build-config=bootstrap-lto`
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

# Bringing the LFS packages into this tree

The completed LFS 13.1-systemd build in
[canopa-linux](https://github.com/kevinard/canopa-linux) supplies build
commands, reviewed file inventories, source hashes, advisory reviews, and
upstream test results. The conversion starts from commit `d86dcc6`.
Recipes here are independent of that checkout: they fetch pinned sources,
build offline with CPS, and install into `$DESTDIR`.

[The inventory](lfs-packages.tsv) maps every final-system LFS entry to its
recipe, outputs, and version here. The temporary `/tools` packages in LFS
chapters 5–7 are bootstrap inputs; CPS represents that phase with the
untrusted stage-0 seed, rather than installing temporary compilers as
ordinary distribution packages. Linux UAPI headers have their own
`devel/linux-headers` recipe and match the maintained kernel series.

## Packaging changes

Libraries and the tools shipped with them are separate outputs of one
recipe. Headers, development links, manuals, translations, and debug
information use facets. For example, Python produces `library/python` and
`devel/python`; GCC produces `devel/gcc` and `system/gcc-libs`; systemd
produces `library/systemd` (libsystemd and libudev) and `system/systemd`.
SQLite's shell is `apps/sqlite`. The inventory lists every split output.

Installation paths use merged `/usr`. LFS's `su tester`, ownership changes,
and writes into an installed compiler do not run in a CPS build. Service
accounts that own packaged files are in [accounts.md](accounts.md),
including D-Bus's `messagebus` account. Privileged executables have explicit manifest modes.
State under `/var` is created by tmpfiles, never shipped in a package.
Glibc's NSS database Makefile is a factory default under `/usr/share`.

The split seed gives each host component the identity of its source-built
replacement. In stage 1, toolchains prefer `bootstrap` before `seed`, so a
source library replaces the corresponding seed component without two
packages owning the same library path. The source math chain (GMP with
C++, MPFR, and MPC) exercises this transition. Bootstrap requests break the
toolchain cycles, such as `build/base` for the recipes it is built from and
Python for Glibc; see [the stages](bootstrap.md#build-cycles).

## Sources and security updates

The recorded LFS advisory audit informed the source versions and patches.
The conversion keeps the maintained kernel 6.12 series and already
updated coreutils, SQLite, util-linux, and systemd. It also updates zlib to
1.4, XZ to 5.8.4, PCRE2 to 10.49, Expat to 2.10.0, OpenSSL to 4.1.0,
Python to 3.15.2, Vim to 9.2.1201, and MarkupSafe to 3.0.4. Glibc 2.44
applies version 4 of LFS's upstream-fixes series; security patches are
named by CVE and retain their upstream origins.

canopa-linux's LFS advisory continuation (`lfs/updates`, reviewed
2026-11-17) later moved Vim to 9.2.1351, past the advisory minimum
9.2.1346, and D-Bus to 1.16.4 and Patch to 2.8.1. For Python 3.15 it moved
flit-core to 4.2.0, setuptools to 84.2.1, and Meson to 1.12.1, which the
[BLFS recipes](blfs-migration.md) were built against. These recipes follow
it from the same source archives, but have not been rebuilt here yet. Its
other changes are already here (OpenSSL 4.1.0 is newer than its 4.0.3) or
are not taken yet. Shadow and systemd are built with Linux-PAM,
as its `pam-system-transition` batch rebuilt them. Linux-PAM links an
earlier `library/systemd` through a [bootstrap request](bootstrap.md#build-cycles),
so it builds before systemd. This tree kept the 6.12 kernel series rather
than its 7.3 kernel.

On 2026-11-28 the recipes moved to the versions of the LFS development book
(r13.1-42-systemd), whose editors build them together: Less 710, Automake
1.20, Flex 2.6.13, Groff 1.25.0, Pkgconf 3.0.10, elfutils 0.197, LZ4
1.11.1, GRUB 2.16, Gzip 1.15, Iana-Etc 20261106, IPRoute2 7.3.0, Kmod
34.3, man-pages 6.20, Shadow 4.20.3, systemd 262.2, and tzdata 2026f.
Releases newer than the book are not taken, except the kernel: it and its
UAPI headers stayed on the 6.12 series, at 6.12.119, until 2026-12-12, when
they moved to the newest stable release, 7.3.8, as Arch, Fedora and
CachyOS ship. The inventory lists the versions.

Sources come from upstream's own release locations, as CONTRIBUTING.md
requires. CPS refused redirected source URLs when these recipes were
converted, so they first used byte-identical LFS, Debian, or Gentoo mirror
archives; CPS now follows HTTPS redirects, and those recipes moved back to
upstream with the same archives. Each recipe's `NOTES.md` names its source
and where to look for new releases. Sources retained from the LFS book
were checked against the recorded hashes. Manifests, local patches, and
archives are pinned independently.

## Validation

`tools/check.sh --distfiles` checks pins, build order, naming, file owners,
and the no-`/var` policy. All 91 concrete recipes passed CPS's second build
with a different job count (`--check-reproducible`). Published builds are
signed and archive their inputs in the local repository. `.cache/logs/`
records build and test results; `.cache/bundles/` holds the signed outputs.
The separate Canopa trust-root template waits for the signing-key ceremony.

Most ordinary packages run the upstream check or test target. Large and
interactive suites use these explicit bootstrap checks:

- Bash runs 76 upstream test drivers plus noninteractive coprocess, array,
  and Unicode checks. Its `FULL_TESTS=1` mode also runs drivers that need
  unrestricted rlimits, a controlling terminal, account fixtures, extra
  locales, and additional test utilities. Diff output is treated as failure.
- Glibc runs a staged-loader execution check; `FULL_TESTS=1` enables the
  upstream suite on a suitably configured worker.
- Binutils runs upstream checks with the epoch variable unset for archive
  timestamp tests. Bootstrap mode excludes LTO groups because the seed
  lacks `lto1`; `FULL_TESTS=1` enables them. Only the exact `gp-gmon`
  failure recorded in the original LFS audit is accepted. Source GCC and
  `build/base` verify native LTO linking. All six DejaGNU tools must report
  passing cases, so an empty test selection cannot count as a successful run.
- GCC compiles and runs C and C++ programs with LTO using the installed compiler;
  `FULL_TESTS=1` enables its DejaGNU suite.
- Perl runs its upstream minimal harness. Its environment regression test
  reads NUL-delimited GNU `env` output so quoting does not alter the bytes
  under test. Python runs 12 offline standard-library suites covering
  JSON, decimal arithmetic, struct, strings, Unicode, zlib, bzip2, LZMA,
  ctypes, hashing, SQLite, and UUIDs, plus an SSL context check. Installed
  bytecode is regenerated serially with fixed paths, a fixed hash seed,
  and checked source hashes instead of installation-time timestamps.
- OpenSSL runs upstream cryptographic and certificate test groups that
  do not need Internet-family sockets. The sandbox allows Unix sockets.
- Vim checks batch editing, regular expressions, Unicode, and file
  output. Its full suite needs a terminal and network access.
- Tcl checks selected offline language suites and its bundled packages;
  the socket policy excludes network channel cases, and database integration
  files needing external MySQL, ODBC, or PostgreSQL clients are omitted.
  Native SQLite and the other bundled package tests remain enabled.
  Expect checks its test
  summaries explicitly and uses the source coreutils terminal utility.
- ACL checks upstream cases that work with the worker's mapped identity,
  plus ACL backup/restore and default inheritance with that UID. Tests
  requiring `root`, `bin`, `daemon`, or `su` need a different worker.
- Gawk runs the upstream suite except the Internet-socket `nonfatal3`
  case. Build-only grep aliases support older test scripts.
- Ninja runs its complete upstream suite with a pinned GoogleTest source.
- Autoconf, Automake, and Libtool run their upstream suites. Autoconf and
  Libtool pass the worker's job count to Autotest. Libtool's test installs
  run with `DESTDIR` unset so their fixtures stay in the test tree; package
  installation still uses the CPS staging root.
- Libelf runs the elfutils suite with debug information enabled for the
  self-inspection cases. Four live-process tests need `ptrace`, which the
  worker denies; they report explicit skips in bootstrap mode, while
  `FULL_TESTS=1` retains them. Offline DWARF and core-file tests remain enabled.
- Inetutils runs its offline suite. Its interface and ping cases report
  explicit skips because the worker denies Internet-family sockets;
  `FULL_TESTS=1` retains those cases for a suitable worker. It is built
  without `traceroute`, which BLFS Traceroute provides.
- Psmisc runs all 77 upstream DejaGNU tests and requires a positive test
  summary. Fuser discovers the socket filesystem's device number with a
  Unix socket, so local process lookup also works when Internet-family
  sockets are unavailable.
- Ncurses checks the staged library and terminfo database without a
  terminal. Python build modules run functional import checks against
  their staged installation without creating bytecode; pyelftools also
  runs its upstream unit tests.
- E2fsprogs runs its upstream suite. Its sparse-filesystem tests need an
  8 TiB logical per-file limit, while the worker retains an 8 GiB limit
  on allocated scratch storage. This allows the 4 TiB sparse-image case
  without omitting it.
- Bubblewrap runs upstream utility tests inside the worker; namespace
  isolation is checked outside it because nested user namespaces are
  denied during builds. Kmod inspects a compiled ELF module fixture, and
  GRUB creates and validates an x86_64 EFI image without installing a
  bootloader on the host.
- Systemd is built with its upstream tests disabled. Installed file,
  dependency, hwdb, and account checks do not replace boot acceptance.
- D-Bus runs its six core test groups as CPS's `builder` user, which
  `build/sandbox`'s `/etc/passwd` lists. Fatal-warning checks remain enabled. Its server test
  retains Unix listeners while bypassing six TCP-first address cases in
  bootstrap mode; `FULL_TESTS=1` retains those inputs. GLib-based test groups
  need GLib, which is outside this LFS package set.
- Procps runs its upstream DejaGNU suite. Its sysctl traversal test reads
  `build/sandbox`'s `/etc/passwd`, checking that paths outside `/proc/sys`
  are rejected.

Upstream's own skips for unavailable platform features remain visible in
logs. Unexpected failures stop publication. These bootstrap checks are not
claims that the complete GCC, Glibc, Python, OpenSSL, or Vim suites passed.

After building, `tools/image.sh` installs the published outputs using only
the Canopa publisher and checks their files, ELF runtime, dependency
closure, and unmanaged content. Build-only bundles are excluded. The
complete image of 118 runtime and development packages passed these checks,
plus native C/C++17 and LTO, Python modules, cryptography, D-Bus session,
system-tool, and installed Autoconf/Automake/Libtool project checks. Its
installed CPS and Bubblewrap also built a reproducible native package
using the Canopa-only `build/base` toolchain.

Boot policy and acceptance tests stay in
`canopa-linux`; its ext4/GRUB boot is evidence for LFS, while Canopa's
Btrfs/systemd-boot images need their own boot acceptance tests.

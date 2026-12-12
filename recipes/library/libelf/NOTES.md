# library/libelf

- Upstream: https://sourceware.org/elfutils/
- Releases: https://sourceware.org/ftp/elfutils/
- Source: sourceware.org's elfutils directory.
- Book: LFS 13.1-systemd, section 8.50 (`docs/lfs-packages.tsv`)
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/elfutils

Version 0.197 comes from the LFS development book (see
docs/lfs-migration.md).

## Patches

- `0001-skip-live-ptrace-tests.patch`: makes `run-backtrace-native.sh`,
  `run-backtrace-data.sh`, `run-backtrace-dwarf.sh` and `run-deleted.sh`
  exit 77 (skipped) unless `CPS_BUILD_FULL_TESTS=1`. These tests attach
  to live processes with ptrace, which the build sandbox denies. A
  Canopa patch, not for upstream. The recipe's `FULL_TESTS` option turns
  them back on for a worker that allows ptrace.

## Build

The recipe builds all of elfutils and publishes three packages:

- `library/libelf`: libelf, its headers (`libelf.h`, `gelf.h`, `nlist.h`,
  `elfutils/elf-knowledge.h`), `libelf.pc`, the licenses, and since 0.197-4
  the libelf man 3 pages. Until 0.197-3 the recipe built only `lib` and
  `libelf`, as LFS does.
- `library/libdw`: libdw (with libdwfl and libdwelf) and libasm, their
  headers and `libdw.pc`. systemd-coredump uses libdw for backtraces.
- `apps/elfutils`: the `eu-*` tools (Arch's `--program-prefix=eu-`), their
  man pages and translations.

Arch splits `elfutils`, `libelf` (libelf, libdw and libasm together) and
`debuginfod`. Here debuginfod stays off: `--disable-debuginfod
--disable-libdebuginfod`, so neither the server nor the client library is
built (it needs libcurl, json-c, libarchive, libmicrohttpd and sqlite), and
the script deletes the debuginfod man pages `doc/` installs regardless.
Static libraries are deleted, unlike Arch. `--enable-deterministic-archives`
follows Arch.

`devel/gettext` builds the translations. No toolchain request closes a
cycle with the bootstrap: zlib, bzip2, xz, zstd, m4 and gettext do not
depend on elfutils.

## Tests

`make check` runs the whole elfutils suite, minus the four live ptrace
tests above. CPS has a `syscall:ptrace` sandbox allowance (wayland uses
it); it could probably replace the patch, but that is untested. Arch skips
three tests that fail with binutils emitting `PT_GNU_SFRAME`
(sourceware bug 34459); they pass with this tree's binutils.

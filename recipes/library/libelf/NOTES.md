# library/libelf

- Upstream: https://sourceware.org/elfutils/
- Releases: https://sourceware.org/ftp/elfutils/
- Source: sourceware.org's elfutils directory.
- Book: LFS 13.1-systemd, section 8.50 (`docs/lfs-packages.tsv`)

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

As LFS does, only `lib` and `libelf` are built and installed, with
`libelf.pc`; debuginfod is disabled (`--enable-libdebuginfod=dummy`) and
the static library is deleted.

## Tests

`make check` runs the whole elfutils suite, minus the four live ptrace
tests above. CPS has a `syscall:ptrace` sandbox allowance (wayland uses
it); it could probably replace the patch, but that is untested.

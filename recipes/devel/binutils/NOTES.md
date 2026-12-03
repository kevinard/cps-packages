# devel/binutils

- Upstream: https://www.gnu.org/software/binutils/
- Releases: https://sourceware.org/pub/binutils/releases/
- Source: sourceware.org's release directory.
- Book: LFS 13.1-systemd, section 8.22 (`docs/lfs-packages.tsv`)

## Build

Binutils is part of the compiler loop (`docs/bootstrap.md`), so it
requests `build/base`, `devel/dejagnu`, `devel/flex` and `devel/perl`
with `bootstrap=#true`.

Configured with LFS's options. As LFS does, the script removes the
static libraries and the gprofng documentation. The recipe publishes
`library/binutils` (the shared libraries) and `devel/binutils` (the
tools).

## Tests

- `make -k check` runs with `SOURCE_DATE_EPOCH` unset, because the
  archive tests check current mtimes on purpose.
- DejaGnu needs `size` on `PATH`, and the stage 0 seed does not ship
  it. The script puts the just-built `size`, alone, in a directory
  ahead of `PATH`, so the other tests keep the toolchain's tools.
- The LTO groups (`lto.exp`, `lto-binutils.exp`) are skipped unless the
  `FULL_TESTS` option is 1: the seed compiler lacks `lto1`. Source GCC
  and `build/base` check LTO linking instead. DejaGnu 1.6 takes
  `--ignore=...exp` for a test file name, so the flag is passed as a
  separate argument.
- Each of the six DejaGnu tools (binutils, gas, ld, gprofng, libctf,
  libsframe) must report passing cases, so an empty selection cannot
  pass.
- Only `FAIL: tmpdir/gp-gmon`, the gprofng failure LFS 13.1 records
  (no calltree), is accepted. Any other unexpected result fails the
  build.

# devel/patch

- Upstream: https://www.gnu.org/software/patch/
- Releases: https://ftp.gnu.org/gnu/patch/
- Source: ftpmirror.gnu.org, GNU's mirror redirector, with ftp.gnu.org as
  the fallback.
- Book: LFS 13.1-systemd, section 8.71 (header comment)

Version 2.8.1 comes from canopa-linux's LFS advisory continuation
(`docs/lfs-migration.md`).

## Build

Patch is in `build/minimal`, so it requests `build/base` with
`bootstrap=#true` like the compiler loop (`docs/bootstrap.md`). It is
configured with `--disable-nls` and its own hardening flags
(`_FORTIFY_SOURCE=3`); the reason is not recorded.

## Tests

`make check` runs the upstream suite.

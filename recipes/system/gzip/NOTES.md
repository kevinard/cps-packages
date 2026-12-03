# system/gzip

- Upstream: https://www.gnu.org/software/gzip/
- Releases: https://ftp.gnu.org/gnu/gzip/
- Source: ftp.gnu.org.
- Book: LFS 13.1-systemd, section 8.66 (Gzip). The version follows the
  LFS development book (r13.1-42-systemd); see `docs/lfs-migration.md`.

## Build

Gzip is part of the compiler loop (`build/base`'s runtime closure), so it
requests `build/base` with `bootstrap=#true`; see `docs/bootstrap.md`.

## Tests

`make check` runs the upstream suite.

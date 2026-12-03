# devel/make

- Upstream: https://www.gnu.org/software/make/
- Releases: https://ftp.gnu.org/gnu/make/
- Source: ftp.gnu.org.
- Book: LFS 13.1-systemd, section 8.70 (`docs/lfs-packages.tsv`)

## Build

Make is part of the compiler loop (`docs/bootstrap.md`), so it requests
`build/base` and `devel/perl` with `bootstrap=#true`.

## Tests

`make check` runs the upstream suite.

# library/gdbm

- Upstream: https://www.gnu.org/software/gdbm/
- Releases: https://ftp.gnu.org/gnu/gdbm/
- Source: ftp.gnu.org.
- Book: LFS 13.1-systemd, section 8.41 (`docs/lfs-packages.tsv`)

## Build

GDBM is part of the compiler loop (`docs/bootstrap.md`), so it requests
`build/base` with `bootstrap=#true`. As LFS does, the `libgdbm_compat`
DBM/NDBM compatibility library is enabled.

The recipe publishes `library/gdbm` (the libraries, headers, info and
translations) and `system/gdbm-tools` (`gdbmtool`, `gdbm_dump`,
`gdbm_load`).

## Tests

`make check` runs the upstream suite.

# devel/groff

- Upstream: https://www.gnu.org/software/groff/
- Releases: https://ftp.gnu.org/gnu/groff/
- Source: ftp.gnu.org.
- Book: LFS 13.1-systemd, section 8.64 (`docs/lfs-packages.tsv`)

## Build

`PAGE=A4` sets the default paper size, the value LFS leaves to the
reader. `make` runs with `-j1`; the reason is not recorded.

## Tests

`make check` runs the upstream suite.

# library/mpfr

- Upstream: https://www.mpfr.org/
- Releases: https://ftp.gnu.org/gnu/mpfr/ and https://www.mpfr.org/mpfr-current/
  (the latter also lists the cumulative patches for the current release)
- Source: GNU's FTP server.
- Book: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/mpfr.html

## Build

- MPFR is in the compiler loop (GCC links it), so it requests
  `build/base` with `bootstrap=#true`; see docs/bootstrap.md. With GMP
  and MPC it is the chain docs/lfs-migration.md describes, where stage
  1's source-built library replaces the seed's.
- `--enable-thread-safe`, as the book configures it.

## Tests

`make check` runs upstream's suite.

# library/mpc

- Upstream: https://www.gnu.org/software/mpc/
- Releases: https://ftp.gnu.org/gnu/mpc/
- Source: GNU's FTP server.
- Book: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/mpc.html

## Build

MPC is in the compiler loop (GCC links it), so it requests `build/base`
with `bootstrap=#true`; see docs/bootstrap.md. With GMP and MPFR it is
the chain docs/lfs-migration.md describes, where stage 1's source-built
library replaces the seed's.

## Tests

`make check` runs upstream's suite.

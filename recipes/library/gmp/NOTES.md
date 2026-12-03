# library/gmp

- Upstream: https://gmplib.org/
- Releases: https://ftp.gnu.org/gnu/gmp/
- Source: ftp.gnu.org.
- Book: LFS 13.1-systemd, section 8.23 (`docs/lfs-packages.tsv`)

## Build

GMP is part of the compiler loop (`docs/bootstrap.md`), so it requests
`build/base` and `devel/m4` with `bootstrap=#true`. The source math chain
(GMP, MPFR, MPC) is where a source library first replaces the seed's copy
in stage 1 (`docs/lfs-migration.md`).

The `sed` on `configure` is LFS's fix for a probe that GCC 15's C23 mode
rejects. `--enable-fat` builds code for every x86_64 CPU and selects it
at run time, instead of tuning for the build machine's CPU; the reason is
not recorded beyond the option itself.

The recipe publishes `library/gmp` (`libgmp`, `gmp.h`, its `.pc` and the
info manual) and `library/gmpxx` (the C++ interface). Libtool `.la`
files are discarded.

## Tests

`make check` runs the upstream suite.

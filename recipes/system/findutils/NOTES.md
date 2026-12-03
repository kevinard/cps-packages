# system/findutils

- Upstream: https://www.gnu.org/software/findutils/
- Releases: https://ftp.gnu.org/gnu/findutils/
- Source: ftp.gnu.org.
- Book: LFS 13.1-systemd, section 8.63 (Findutils)

## Patches

- `0001-locate-state-at-boot.patch`: removes the `install-data-hook` that
  creates the locate database directory (`/var/lib/locate`) at install
  time, in `locate/Makefile.am` and `Makefile.in`. The configured database
  path stays the same. No package ships files under `/var`. Local, not
  submitted upstream.

## Build

Findutils is part of the compiler loop (`build/base`'s runtime closure),
so it requests `build/base` with `bootstrap=#true`; see
`docs/bootstrap.md`. `--localstatedir=/var/lib/locate` follows the book.
The script writes `/usr/lib/tmpfiles.d/canopa-lfs-findutils.conf`, which
the manifest declares, so the directory is created at boot.

## Tests

`make check VERBOSE=yes -k` runs the upstream suite.

# library/libksba

- Upstream: https://www.gnupg.org/software/libksba/
- Releases: https://www.gnupg.org/ftp/gcrypt/libksba/
- Source: GnuPG's download server.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libksba.html

Version 1.9.1 comes from the BLFS development book (see
docs/blfs-migration.md); canopa-linux built 1.8.0.

## Build

The toolchain requests `apps/libgpg-error-tools` for `gpgrt-config`,
which configure uses to find libgpg-error.

## Tests

`make check` runs.

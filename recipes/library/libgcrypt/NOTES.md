# library/libgcrypt

- Upstream: https://www.gnupg.org/software/libgcrypt/
- Releases: https://www.gnupg.org/ftp/gcrypt/libgcrypt/
- Source: GnuPG's download server.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libgcrypt.html

Version 1.12.4 comes from the BLFS development book (see
docs/blfs-migration.md); canopa-linux built 1.12.2.

## Build

As the book does, the script also builds the HTML and plain-text manuals
with `makeinfo` (`devel/texinfo`). The toolchain requests
`apps/libgpg-error-tools` for `gpgrt-config`, which configure uses to find
libgpg-error. The recipe publishes `library/libgcrypt` (the library,
headers, Autoconf macro, Info manual and documentation) and
`apps/libgcrypt-tools` (`dumpsexp`, `hmac256`, `mpicalc` and the man
page).

## Tests

`make check` runs.

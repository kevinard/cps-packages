# library/libgpg-error

- Upstream: https://www.gnupg.org/software/libgpg-error/
- Releases: https://www.gnupg.org/ftp/gcrypt/libgpg-error/
- Source: GnuPG's download server.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libgpg-error.html

## Build

The recipe publishes `library/libgpg-error` (the library, headers,
Autoconf macro, Common Lisp bindings, Info manual, translations) and
`apps/libgpg-error-tools` (`gpg-error`, `gpgrt-config` and the man
pages). Other recipes that configure against libgpg-error or libgcrypt
with Autoconf need the tools package for `gpgrt-config`.

## Tests

`make check` runs. Some tests look up the current user, which needs the
`builder` entry in the build sandbox's `/etc/passwd` (see commit
`7c11aa8`).

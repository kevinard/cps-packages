# apps/gnupg2

- Upstream: https://www.gnupg.org/
- Releases: https://www.gnupg.org/ftp/gcrypt/gnupg/
- Source: GnuPG's own download server.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/gnupg.html

## Build

As the book does, the script builds the HTML and plain-text manuals with
`makeinfo` and installs them with the Texinfo sources. The PDF manual is
not built: it needs TeX.

## Tests

`make check` runs the upstream suite.

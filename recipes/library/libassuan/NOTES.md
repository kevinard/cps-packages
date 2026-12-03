# library/libassuan

- Upstream: https://www.gnupg.org/software/libassuan/
- Releases: https://www.gnupg.org/ftp/gcrypt/libassuan/
- Source: GnuPG's download server.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libassuan.html

## Build

As the book does, the script also builds the HTML and plain-text manuals
with `makeinfo`, so the toolchain requests `devel/texinfo`.

## Tests

`make check` runs.

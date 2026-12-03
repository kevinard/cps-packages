# apps/ed

- Upstream: https://www.gnu.org/software/ed/
- Releases: https://ftp.gnu.org/gnu/ed/
- Source: GNU's FTP server.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/ed.html

## Build

The release is an lzip archive, which the script unpacks with `bsdtar`;
that is why the toolchain requests `apps/libarchive-tools`.

## Tests

`make check` runs the upstream suite.

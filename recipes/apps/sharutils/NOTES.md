# apps/sharutils

- Upstream: https://www.gnu.org/software/sharutils/
- Releases: https://ftp.gnu.org/gnu/sharutils/
- Source: ftpmirror.gnu.org, GNU's mirror redirector.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/sharutils.html

## Patches

- `0001-sharutils-4-15-2-consolidated-1.patch`: BLFS's patch. It fixes
  compile errors with current GCC and several security issues, from the
  book's earlier commands and a bug-gnu-utils post. Upstream status: not
  submitted.

## Build

As the book does, the script runs `autoreconf -fiv` after the patch,
which is why the toolchain requests `build/autotools`.

## Tests

`make check` runs the upstream suite.

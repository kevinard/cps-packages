# devel/nasm

- Upstream: https://www.nasm.us/
- Releases: https://www.nasm.us/pub/nasm/releasebuilds/
- Source: NASM's release directory.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/nasm.html#nasm

## Build

The optional prebuilt documentation tarball is not used.

## Tests

Not run yet. The book says NASM has no test suite, but upstream ships
two: `make test` (`test/performtest.pl`) and `make travis`
(`travis/nasm-t.py`).

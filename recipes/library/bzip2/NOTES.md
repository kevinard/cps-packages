# library/bzip2

- Upstream: https://sourceware.org/bzip2/
- Releases: https://sourceware.org/pub/bzip2/
- Source: sourceware.org.
- Book: LFS 13.1-systemd, section 8.7 (`docs/lfs-packages.tsv`)

## Patches

- `0001-bzip2-1-0-8-install-docs-1.patch`: LFS's patch. It makes `make
  install` install the pre-formatted documentation. Not submitted
  upstream.

## Build

bzip2 is part of the compiler loop (`docs/bootstrap.md`), so it requests
`build/base` with `bootstrap=#true`.

As LFS does, the `sed`s make the installed links relative and put the man
pages under `/usr/share/man`; the shared library is built with
`Makefile-libbz2_so`, `bzip2` is the shared-linked binary, and the static
`libbz2.a` is removed.

The recipe publishes `library/bzip2` (`libbz2`, its header and the
documentation) and `system/bzip2` (the programs).

## Tests

The default `make` target runs bzip2's own sample compression checks.

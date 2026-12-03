# library/zlib

- Upstream: https://zlib.net/
- Releases: https://zlib.net/ (older releases move to
  https://zlib.net/fossils/)
- Source: zlib.net's `fossils` directory, which keeps every release at a
  stable URL.
- Book: LFS 13.1-systemd, section 8.6 (Zlib)

## Build

Zlib is part of the compiler loop (`build/base`'s runtime closure), so it
requests `build/base` with `bootstrap=#true`; see `docs/bootstrap.md`.
Version 1.4 includes the fixes of LFS advisory sa-13.1-104. The build
passes hardening flags (`_FORTIFY_SOURCE=3`, full RELRO) to `configure`.
The static `libz.a` is discarded: the shared library is the supported
ABI.

## Tests

`make check` runs the upstream tests.

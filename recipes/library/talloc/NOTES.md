# library/talloc

- Upstream: https://talloc.samba.org/
- Releases: https://www.samba.org/ftp/talloc/
- Source: Samba's download directory.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/talloc.html#talloc

## Build

talloc builds with Samba's waf, so the toolchain requests `build/python`.
It also needs `apps/which`; without these two the build failed.

## Tests

`make test` runs the upstream suite.

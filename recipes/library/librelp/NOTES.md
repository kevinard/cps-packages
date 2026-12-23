# library/librelp

- Upstream: https://www.librelp.com/ (repository: https://github.com/rsyslog/librelp)
- Releases: https://github.com/rsyslog/librelp/releases
- Source: rsyslog's download server, with the identical GitHub release
  asset as a fallback.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/librelp

## Build

TLS through OpenSSL only (`--disable-tls --enable-tls-openssl`): upstream
builds both the GnuTLS and the OpenSSL driver by default, and the tree's
rsyslog uses OpenSSL for its TLS too, so one TLS library serves both. Arch
and Fedora build both drivers. Valgrind tests are off: valgrind is not
packaged.

Used by `system/rsyslog`'s `omrelp` and `imrelp`.

## Tests

`make check` runs the suite: plain and TLS RELP sessions on loopback,
hence `socket:inet`. `devel/python` is in the toolchain because the test
framework picks free ports with it; without it every test fails to bind.
`tls-gtls-certvalid-no-trust-anchor.sh` skips itself (GnuTLS only), and
the other GnuTLS-only tests are left out by configure. A failing run
prints `tests/test-suite.log`.

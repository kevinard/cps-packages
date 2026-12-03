# library/gnutls

- Upstream: https://www.gnutls.org/
- Releases: https://www.gnupg.org/ftp/gcrypt/gnutls/
- Source: the GnuPG project's FTP directory, where GnuTLS releases are
  published.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/gnutls.html#gnutls

## Build

As the book does, the default trust store is p11-kit
(`--with-default-trust-store-pkcs11='pkcs11:'`). The recipe publishes
`library/gnutls` (the libraries, headers, docs, info and translations)
and `apps/gnutls` (the tools and section 1 man pages).

## Tests

`make check` runs the upstream suite. The toolchain requests
`system/ca-certificates` so the trust store the tests load exists
(commit f640c89).

## Workarounds

The TCP Fast Open test connects on loopback, so the recipe allows
`socket:inet` and `socket:inet6`.

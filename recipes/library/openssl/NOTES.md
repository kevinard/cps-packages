# library/openssl

- Upstream: https://www.openssl.org/ and https://github.com/openssl/openssl
- Releases: https://github.com/openssl/openssl/releases
- Source: the project's GitHub release asset.
- Book: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/openssl.html

The recipe takes OpenSSL 4.1.0, newer than the book's, after canopa-linux's
LFS advisory audit (docs/lfs-migration.md).

## Build

- The book's configuration: `/etc/ssl` as `OPENSSLDIR`, shared libraries,
  zlib loaded at run time (`zlib-dynamic`). `INSTALL_LIBS=` leaves out
  the static libraries and `MANSUFFIX=ssl` keeps the manual pages from
  clashing with other packages', as the book installs them.
- Two packages: `library/openssl` (libraries, headers, engines and
  providers, `/etc/ssl`, manual pages, documentation) and
  `system/openssl` (the programs; the package requires Perl).

## Tests

`make test` runs a selected set of groups: EVP, KDF, ciphers, digests,
X.509 and verification, PKCS#12, CMS, `pkeyutl`, bignum, EC and the
random generator. These cover the cryptographic and certificate code
without Internet-family sockets, which the sandbox denies by default
(docs/lfs-migration.md).

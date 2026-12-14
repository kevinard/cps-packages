# library/leancrypto

- Upstream: https://leancrypto.org/ and https://github.com/smuellerDD/leancrypto
- Releases: https://leancrypto.org/leancrypto/releases/
- Source: the release tarball from leancrypto.org, upstream's own release
  location. It is signed (`.asc` next to it, ECDSA key
  `342C4E3A39EA5F19909BE38AAE5D0DA3FD092353`); GitHub has only tag
  archives, which Arch uses.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/leancrypto

## Build

Written for GnuTLS's ML-KEM and ML-DSA (#22); `library/gnutls` builds
`--with-leancrypto`, as Arch and Fedora do.

- Upstream's Meson options, as Arch builds them, with
  `--buildtype=plain` so the distribution flags apply instead of the
  project's `optimization=3` (CONTRIBUTING.md, "Compiler flags").
- The static libraries are deleted: Canopa ships shared libraries only.
- Two packages: `library/leancrypto` (`libleancrypto` and
  `libleancrypto-fips`, headers, pkg-config files) and `apps/leancrypto`
  (`lc_x509_generator`, `lc_pkcs7_generator` and the checksum programs in
  `/usr/libexec/leancrypto`), so GnuTLS does not pull in the tools.
- The soname carries the minor version (`libleancrypto.so.1.9`), so a
  1.10 release needs `library/gnutls` rebuilt against it.
- The license: leancrypto's own code is BSD-3-Clause (the text in
  `LICENSE.bsd`) or GPL-2.0, and it carries code under CC0-1.0 and MIT
  (`LICENSE`).

## Tests

`meson test --suite regression` runs the regression suite. The
`performance` suite only benchmarks, runs serially with timeouts of up to
2000 seconds, and is left out.

The toolchain requests `apps/jq` for the status JSON test.

The 26 "OpenSSL Interop" X.509 and PKCS#8 tests skip: they run only when
`/usr/bin/openssl` exists, and the toolchain leaves OpenSSL out. With
`system/openssl` 4.1.0 in the toolchain, 11 of them failed: leancrypto
could not sign with or verify an OpenSSL-generated certificate and key.
Upstream's `siggen_tester.sh` skips them on Arch, RHEL 9 and FreeBSD
("OpenSSL somehow returns strange data"), and the same failure
reproduces on Arch with its own leancrypto 1.9.1 and OpenSSL 4.1.1 once
that skip is removed. leancrypto's own key generation, signing and
verification tests pass.

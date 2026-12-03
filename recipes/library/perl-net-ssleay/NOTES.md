# library/perl-net-ssleay

- Upstream: https://metacpan.org/release/Net-SSLeay
- Releases: https://metacpan.org/dist/Net-SSLeay
- Source: CPAN, from the author's directory on `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-net-ssleay

## Patches

- `0001-net-ssleay-1-96-openssl4-fixes-2.patch`: BLFS's patch for building
  against OpenSSL 4, which the tree ships. Its five commits drop SSLv3 and
  the fixed-version TLS methods that OpenSSL 4 removed, treat
  `ASN1_STRING` as opaque, stop the tests expecting SSLv2 Client Hello
  support, and give `OPENSSL_info()` a default in the tests. Version 2
  also works with an older ExtUtils::ParseXS. Upstream status: awaiting
  review (p5-net-ssleay pull request 553).

## Build

`Makefile.PL` runs with `MAN3EXT=3pm`, so the manual pages are named
`*.3pm`, apart from the manuals of dual-life modules in Perl's core. `make
install` sets `SITEARCHEXP` inside `$DESTDIR`, so ExtUtils::Install reads
no older `.packlist` from the build root. Both come from canopa-linux's
script.

The toolchain requests `system/openssl` because `Makefile.PL` runs
`openssl version` to check the OpenSSL it builds against.

## Tests

The sandbox allows `socket:inet`: the tests serve and connect on loopback.

## Workarounds

The installer writes the XS module's `.so` read-only, and CPS strips
binaries in place, so the script makes the installed `.so` files writable
(`chmod u+w`).

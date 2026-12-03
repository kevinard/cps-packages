# library/perl-xml-libxslt

- Upstream: https://metacpan.org/release/XML-LibXSLT
- Releases: https://metacpan.org/dist/XML-LibXSLT
- Source: CPAN, from the author's directory on `www.cpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-modules.html#perl-xml-libxslt

## Build

`Makefile.PL` runs with `MAN3EXT=3pm`, so the manual pages are named
`*.3pm`, apart from the manuals of dual-life modules in Perl's core. `make
install` sets `SITEARCHEXP` inside `$DESTDIR`, so ExtUtils::Install reads
no older `.packlist` from the build root. Both come from canopa-linux's
script.

## Tests

The sandbox allows `socket:inet`: `t/14security.t` reserves a port on
127.0.0.1.

## Workarounds

The installer writes the XS module's `.so` read-only, and CPS strips
binaries in place, so the script makes the installed `.so` files writable
(`chmod u+w`).

# library/perl-uri

- Upstream: https://github.com/libwww-perl/URI
- Releases: https://metacpan.org/dist/URI
- Source: CPAN, from the author's directory on `www.cpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-modules.html#perl-uri

## Build

`Makefile.PL` runs with `MAN3EXT=3pm`, so the manual pages are named
`*.3pm`, apart from the manuals of dual-life modules in Perl's core. `make
install` sets `SITEARCHEXP` inside `$DESTDIR`, so ExtUtils::Install reads
no older `.packlist` from the build root. Both come from canopa-linux's
script.

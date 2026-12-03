# library/perl-xml-sax-base

- Upstream: https://metacpan.org/release/XML-SAX-Base
- Releases: https://metacpan.org/dist/XML-SAX-Base
- Source: CPAN (`cpan.metacpan.org`)
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-xml-sax-base

## Build

`Makefile.PL` runs with `MAN3EXT=3pm`, so the manual pages are `*.3pm`,
distinct from the `*.3` pages of Perl's core modules, which a dual-life
module would otherwise collide with.

`devel/python` is in the toolchain only for the script step that strips
`$DESTDIR` from the `.packlist` files and checks every entry exists.

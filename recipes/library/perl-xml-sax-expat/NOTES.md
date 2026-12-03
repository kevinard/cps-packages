# library/perl-xml-sax-expat

- Upstream: https://metacpan.org/release/XML-SAX-Expat
- Releases: https://metacpan.org/dist/XML-SAX-Expat
- Source: CPAN (`cpan.metacpan.org`)
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-modules.html#perl-xml-simple

## Build

- `perl Makefile.PL MAN3EXT=3pm` keeps the module's manual pages apart
  from the dual-life modules in the Perl core.
- `pure_install` runs with `SITEARCHEXP` inside `$DESTDIR`, so MakeMaker
  reads earlier installation records only from the fresh staging tree.
- `devel/python` is in the toolchain only for the script step that strips
  `$DESTDIR` from the `.packlist` files and checks every entry exists.

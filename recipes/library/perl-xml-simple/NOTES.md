# library/perl-xml-simple

- Upstream: https://metacpan.org/release/XML-Simple
- Releases: https://metacpan.org/dist/XML-Simple
- Source: CPAN (`www.cpan.org`)
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-modules.html#perl-xml-simple

## Build

- `perl Makefile.PL MAN3EXT=3pm` keeps the module's manual pages apart
  from the dual-life modules in the Perl core.
- The install runs with `SITEARCHEXP` inside `$DESTDIR`, so MakeMaker
  reads earlier installation records only from the fresh staging tree.
- `devel/python` is in the toolchain only for the script step that strips
  `$DESTDIR` from the `.packlist` files and checks every entry exists.

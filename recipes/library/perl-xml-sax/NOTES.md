# library/perl-xml-sax

- Upstream: https://metacpan.org/release/XML-SAX
- Releases: https://metacpan.org/dist/XML-SAX
- Source: CPAN (`cpan.metacpan.org`)
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-xml-sax

## Build

- `perl Makefile.PL MAN3EXT=3pm` keeps the module's manual pages apart
  from the dual-life modules in the Perl core.
- `pure_install` runs with `SITEARCHEXP` inside `$DESTDIR`, so MakeMaker
  reads earlier installation records only from the fresh staging tree,
  not the build root.
- After the install, the script runs XML::SAX's parser registry hook
  against the staged modules (`PERL5LIB` in `$DESTDIR`) to register
  `XML::SAX::PurePerl` in `ParserDetails.ini`, instead of writing to the
  host. The manifest marks that file `preserve=#true`.
- The manifest lists the `XML/SAX/` files one by one rather than the whole
  directory; the reason is not recorded.
- `devel/python` is in the toolchain only for the script step that strips
  `$DESTDIR` from the `.packlist` files and checks every entry exists.

# library/perl-xml-writer

- Upstream: https://metacpan.org/release/XML-Writer
- Releases: https://metacpan.org/dist/XML-Writer
- Source: CPAN (`www.cpan.org`)
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-modules.html#perl-xml-writer

## Build

`Makefile.PL` runs with `MAN3EXT=3pm`, so the manual pages are `*.3pm`,
distinct from the `*.3` pages of Perl's core modules, which a dual-life
module would otherwise collide with.

`devel/python` is in the toolchain only for the script step that strips
`$DESTDIR` from the `.packlist` files and checks every entry exists.

## License

`LicenseRef-XML-Writer`: a two-line "permitted under any circumstances"
notice with no SPDX identifier (Fedora calls it UltraPermissive).
`LICENSE` is installed.

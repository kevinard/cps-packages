# library/perl-xml-namespacesupport

- Upstream: https://github.com/perigrin/xml-namespacesupport
- Releases: https://metacpan.org/dist/XML-NamespaceSupport
- Source: CPAN, from the author's directory on `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-xml-namespacesupport

## Build

`Makefile.PL` runs with `MAN3EXT=3pm`, so the manual pages are `*.3pm`,
distinct from the `*.3` pages of Perl's core modules, which a dual-life
module would otherwise collide with.

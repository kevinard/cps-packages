# library/perl-sgmlspm

- Upstream: https://metacpan.org/release/SGMLSpm
- Releases: https://metacpan.org/dist/SGMLSpm
- Source: CPAN, from the author's directory on `www.cpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-modules.html#perl-sgmlspm

## Build

`Makefile.PL` runs with `MAN3EXT=3pm`, so the manual pages are named
`*.3pm`, apart from the manuals of dual-life modules in Perl's core. `make
install` sets `SITEARCHEXP` inside `$DESTDIR`, so ExtUtils::Install reads
no older `.packlist` from the build root. Both come from canopa-linux's
script.

The tarball ships `MYMETA.yml` read-only and `Makefile.PL` rewrites it, so
the script makes it writable first. The script links `usr/bin/sgmlspl` to
`sgmlspl.pl`, as the book does.

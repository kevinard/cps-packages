# library/perl-test2-plugin-nowarnings

- Upstream: https://metacpan.org/release/Test2-Plugin-NoWarnings
- Releases: https://metacpan.org/dist/Test2-Plugin-NoWarnings
- Source: CPAN, from the author's directory on `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-test2-plugin-nowarnings

## Build

`Makefile.PL` runs with `MAN3EXT=3pm`, so the manual pages are named
`*.3pm`, apart from the manuals of dual-life modules in Perl's core. `make
install` sets `SITEARCHEXP` inside `$DESTDIR`, so ExtUtils::Install reads
no older `.packlist` from the build root. Both come from canopa-linux's
script.

# library/perl-namespace-clean

- Upstream: https://metacpan.org/release/namespace-clean
- Releases: https://metacpan.org/dist/namespace-clean
- Source: CPAN, from the author's directory on `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-namespace-clean

## Build

`Makefile.PL` runs with `MAN3EXT=3pm`, so the manual pages are named
`*.3pm`, apart from the manuals of dual-life modules in Perl's core. `make
install` sets `SITEARCHEXP` inside `$DESTDIR`, so ExtUtils::Install reads
no older `.packlist` from the build root. Both come from canopa-linux's
script.

The tarball has no license file. The script installs
`lib/namespace/clean.pm`, whose POD holds the copyright and license
statement, under `usr/share/licenses/perl-namespace-clean/`.

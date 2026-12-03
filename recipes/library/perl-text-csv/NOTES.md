# library/perl-text-csv

- Upstream: https://metacpan.org/release/Text-CSV
- Releases: https://metacpan.org/dist/Text-CSV
- Source: CPAN, from the author's directory on `www.cpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-modules.html#perl-text-csv

## Build

`Makefile.PL` runs with `MAN3EXT=3pm`, so the manual pages are named
`*.3pm`, apart from the manuals of dual-life modules in Perl's core. `make
install` sets `SITEARCHEXP` inside `$DESTDIR`, so ExtUtils::Install reads
no older `.packlist` from the build root. Both come from canopa-linux's
script.

The toolchain requests `library/perl-test-simple` for the tests. Upstream
lists Test::More among the runtime requirements, but the module never
loads it, so the package does not require `perl-test-simple`.

The tarball has no license file; its `README.md` holds the copyright and
license statement, so the script installs it under
`usr/share/licenses/perl-text-csv/`.

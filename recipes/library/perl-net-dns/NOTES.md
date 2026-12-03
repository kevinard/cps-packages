# library/perl-net-dns

- Upstream: https://metacpan.org/release/Net-DNS
- Releases: https://metacpan.org/dist/Net-DNS
- Source: CPAN, from the author's directory on `www.cpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-modules.html#perl-net-dns

## Build

The version is the BLFS development book's (r13.1-712), newer than the
13.1 page above; see `docs/blfs-migration.md`.

`Makefile.PL` runs with `MAN3EXT=3pm`, so the manual pages are named
`*.3pm`, apart from the manuals of dual-life modules in Perl's core. `make
install` sets `SITEARCHEXP` inside `$DESTDIR`, so ExtUtils::Install reads
no older `.packlist` from the build root. Both come from canopa-linux's
script.

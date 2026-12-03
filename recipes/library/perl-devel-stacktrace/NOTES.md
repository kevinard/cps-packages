# library/perl-devel-stacktrace

- Upstream: https://metacpan.org/release/Devel-StackTrace
- Releases: https://metacpan.org/dist/Devel-StackTrace
- Source: CPAN, the author's directory `authors/id/D/DR/DROLSKY/` on
  `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-devel-stacktrace

## Build

`Makefile.PL` runs with `MAN3EXT=3pm`, so the manual pages are `*.3pm`,
distinct from the `*.3` pages of Perl's core modules, which a dual-life
module would otherwise collide with.

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

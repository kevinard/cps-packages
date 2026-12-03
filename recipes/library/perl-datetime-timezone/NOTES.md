# library/perl-datetime-timezone

- Upstream: https://metacpan.org/release/DateTime-TimeZone
- Releases: https://metacpan.org/dist/DateTime-TimeZone
- Source: CPAN, the author's directory `authors/id/D/DR/DROLSKY/` on
  `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-datetime-timezone

## Build

`perl -I. Makefile.PL` puts the source root on `@INC` for distributions
that bundle an old Module::Install backend in `inc/`. `MAN3EXT=3pm`
keeps the module's manual pages distinct from those of the dual-life
modules in Perl's core. `make install` sets `SITEARCHEXP` inside
`$DESTDIR`, so MakeMaker reads earlier installation records only from
the fresh staging tree.

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

## Tests

The toolchain requests `perl-test-fatal` and `perl-test-requires`,
upstream test requirements.

A dependency scan of the perl drafts added `perl-namespace-autoclean`
and `perl-specio`: the package requires both at runtime, but the
toolchain did not provide them, so the tests could not load the module.

# library/perl-list-someutils-xs

- Upstream: https://metacpan.org/release/List-SomeUtils-XS
- Releases: https://metacpan.org/dist/List-SomeUtils-XS
- Source: CPAN, the author's directory `authors/id/D/DR/DROLSKY/` on
  `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-list-someutils-xs

## Build

`MAN3EXT=3pm` keeps the module's manual pages distinct from those of the
dual-life modules in Perl's core. `make install` sets `SITEARCHEXP`
inside `$DESTDIR`, so MakeMaker reads earlier installation records only
from the fresh staging tree.

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

## Tests

The toolchain requests `perl-test-leaktrace` and `perl-test-warnings`,
upstream test requirements.

## Workarounds

The installer writes the compiled `.so` modules read-only, and CPS
strips them in place, so the script makes them writable with
`chmod u+w`.

# library/perl-list-moreutils

- Upstream: https://metacpan.org/release/List-MoreUtils
- Releases: https://metacpan.org/dist/List-MoreUtils
- Source: CPAN, the author's directory `authors/id/R/RE/REHSACK/` on
  `www.cpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-modules.html#perl-list-moreutils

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

The toolchain requests `perl-test-leaktrace`, an upstream test
requirement; without Test::LeakTrace the suite skips its leak checks. A
dependency scan of the perl drafts found it missing.

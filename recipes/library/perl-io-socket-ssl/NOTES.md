# library/perl-io-socket-ssl

- Upstream: https://github.com/noxxi/p5-io-socket-ssl
- Releases: https://metacpan.org/dist/IO-Socket-SSL
- Source: CPAN, the author's directory `authors/id/S/SU/SULLR/` on
  `www.cpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-modules.html#perl-io-socket-ssl

## Build

`MAN3EXT=3pm` keeps the module's manual pages distinct from those of the
dual-life modules in Perl's core. `make install` sets `SITEARCHEXP`
inside `$DESTDIR`, so MakeMaker reads earlier installation records only
from the fresh staging tree.

The tarball has no license file; the COPYRIGHT section of
`lib/IO/Socket/SSL.pod` carries the license statement, so the script
installs that file as the license text.

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

## Tests

The tests serve and connect on the loopback addresses, so the recipe
allows `socket:inet` and `socket:inet6` (added with CPS's per-recipe
sandbox allowances).

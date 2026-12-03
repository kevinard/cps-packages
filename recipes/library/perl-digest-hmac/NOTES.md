# library/perl-digest-hmac

- Upstream: https://metacpan.org/release/Digest-HMAC
- Releases: https://metacpan.org/dist/Digest-HMAC
- Source: CPAN, the author's directory `authors/id/A/AR/ARODLAND/` on
  `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-modules.html#perl-net-dns
  (the header points at the Net::DNS entry)

## Build

`MAN3EXT=3pm` keeps the module's manual pages distinct from those of the
dual-life modules in Perl's core. `make install` sets `SITEARCHEXP`
inside `$DESTDIR`, so MakeMaker reads earlier installation records only
from the fresh staging tree.

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

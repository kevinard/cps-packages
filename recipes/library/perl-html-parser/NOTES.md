# library/perl-html-parser

- Upstream: https://github.com/libwww-perl/HTML-Parser
- Releases: https://metacpan.org/dist/HTML-Parser
- Source: CPAN, the author's directory `authors/id/O/OA/OALDERS/` on
  `www.cpan.org`. The book's checksum for 3.87 was wrong, so the tarball
  was checked against CPAN's `CHECKSUMS` file (docs/blfs-migration.md).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-modules.html#perl-html-parser
  (the version, 3.87, follows the BLFS development book r13.1-712; see
  docs/blfs-migration.md)

## Build

`MAN3EXT=3pm` keeps the module's manual pages distinct from those of the
dual-life modules in Perl's core. `make install` sets `SITEARCHEXP`
inside `$DESTDIR`, so MakeMaker reads earlier installation records only
from the fresh staging tree.

The toolchain requests `perl-clone`, added with the move to the
development book's version and dependencies. Nothing in the 3.87 tarball
uses Clone directly; HTTP::Message, which the package requires, does.

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

## Workarounds

The installer writes the compiled `.so` modules read-only, and CPS
strips them in place, so the script makes them writable with
`chmod u+w`.

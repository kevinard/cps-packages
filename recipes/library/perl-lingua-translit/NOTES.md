# library/perl-lingua-translit

- Upstream: https://metacpan.org/release/Lingua-Translit
- Releases: https://metacpan.org/dist/Lingua-Translit
- Source: CPAN, the author's directory `authors/id/A/AL/ALINKE/` on
  `www.cpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-modules.html#perl-lingua-translit

## Build

`MAN3EXT=3pm` keeps the module's manual pages distinct from those of the
dual-life modules in Perl's core. `make install` sets `SITEARCHEXP`
inside `$DESTDIR`, so MakeMaker reads earlier installation records only
from the fresh staging tree.

The tarball has no license file; its `README` carries the copyright and
license statement, so the script installs it as the license text.

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

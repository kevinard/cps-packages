# library/perl-file-find-rule

- Upstream: https://metacpan.org/release/File-Find-Rule
- Releases: https://metacpan.org/dist/File-Find-Rule
- Source: CPAN, the author's directory `authors/id/R/RC/RCLAMP/` on
  `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-file-find-rule

## Build

`MAN3EXT=3pm` keeps the module's manual pages distinct from those of the
dual-life modules in Perl's core. `make install` sets `SITEARCHEXP`
inside `$DESTDIR`, so MakeMaker reads earlier installation records only
from the fresh staging tree.

The tarball has no license file; the COPYRIGHT section of
`lib/File/Find/Rule.pm` carries the license statement, so the script
installs that file as the license text.

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

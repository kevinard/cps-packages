# library/perl-file-copy-recursive

- Upstream: https://metacpan.org/release/File-Copy-Recursive
- Releases: https://metacpan.org/dist/File-Copy-Recursive
- Source: CPAN, the author's directory `authors/id/D/DM/DMUEY/` on
  `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-file-copy-recursive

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

## Tests

The toolchain requests `perl-path-tiny`, `perl-test-deep`,
`perl-test-fatal`, `perl-test-file` and `perl-test-warnings`, upstream
test requirements.

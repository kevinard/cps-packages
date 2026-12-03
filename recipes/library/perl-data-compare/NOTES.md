# library/perl-data-compare

- Upstream: https://metacpan.org/dist/Data-Compare
- Releases: https://metacpan.org/dist/Data-Compare
- Source: CPAN (`www.cpan.org`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-modules.html#perl-data-compare

## Build

- `MAN3EXT=3pm` keeps the module's manual pages apart from those of
  dual-life modules in the Perl core.
- The install passes `SITEARCHEXP` under `$DESTDIR`, so MakeMaker reads
  earlier installation records only from the fresh staging tree, not from
  the build root.
- Besides the usual license files, the script installs `ARTISTIC.txt`,
  `GPL2.txt` and `lib/Data/Compare.pm`, whose POD carries the license
  statement.
- MakeMaker writes `$DESTDIR` into the `.packlist`; an inline Python
  script (hence `devel/python` in the toolchain) strips the prefix and
  checks every entry against the staged files.

## Tests

`make test TEST_VERBOSE=1` runs the module's suite.

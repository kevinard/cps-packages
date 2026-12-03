# library/perl-b-hooks-endofscope

- Upstream: https://github.com/karenetheridge/B-Hooks-EndOfScope
- Releases: https://metacpan.org/dist/B-Hooks-EndOfScope
- Source: CPAN (`cpan.metacpan.org`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-b-hooks-endofscope

## Build

- `MAN3EXT=3pm` keeps the module's manual pages apart from those of
  dual-life modules in the Perl core.
- The install passes `SITEARCHEXP` under `$DESTDIR`, so MakeMaker reads
  earlier installation records only from the fresh staging tree, not from
  the build root.
- MakeMaker writes `$DESTDIR` into the `.packlist`; an inline Python
  script (hence `devel/python` in the toolchain) strips the prefix and
  checks every entry against the staged files.

## Tests

`make test TEST_VERBOSE=1` runs the module's suite.

# library/perl-alien-build

- Upstream: https://metacpan.org/dist/Alien-Build
- Releases: https://metacpan.org/dist/Alien-Build
- Source: CPAN (`cpan.metacpan.org`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-alien-build

## Build

- `Makefile.PL` runs with `-I.`, so the bundled build helpers load from
  the source tree (the recipe's comment names old bundled Module::Install
  backends).
- `MAN3EXT=3pm` keeps the module's manual pages apart from those of
  dual-life modules in the Perl core.
- The install passes `SITEARCHEXP` under `$DESTDIR`, so MakeMaker reads
  earlier installation records only from the fresh staging tree, not from
  the build root.
- The package requires a compiler, `make` and `pkgconf` at run time:
  Alien::Build builds and probes libraries for the modules that use it.
- MakeMaker writes `$DESTDIR` into the `.packlist`; an inline Python
  script (hence `devel/python` in the toolchain) strips the prefix and
  checks every entry against the staged files.

## Tests

`make test TEST_VERBOSE=1` runs the module's suite.

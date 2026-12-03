# library/perl-class-data-inheritable

- Upstream: https://metacpan.org/dist/Class-Data-Inheritable
- Releases: https://metacpan.org/dist/Class-Data-Inheritable
- Source: CPAN (`cpan.metacpan.org`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-class-data-inheritable

## Build

MakeMaker writes `$DESTDIR` into the `.packlist`; an inline Python script
(hence `devel/python` in the toolchain) strips the prefix and checks every
entry against the staged files.

## Tests

`make test TEST_VERBOSE=1` runs the module's suite.

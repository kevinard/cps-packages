# library/perl-business-isbn-data

- Upstream: https://github.com/briandfoy/business-isbn-data
- Releases: https://metacpan.org/dist/Business-ISBN-Data
- Source: CPAN (`cpan.metacpan.org`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-business-isbn-data

## Build

MakeMaker writes `$DESTDIR` into the `.packlist`; an inline Python script
(hence `devel/python` in the toolchain) strips the prefix and checks every
entry against the staged files.

## Tests

`make test TEST_VERBOSE=1` runs the module's suite.

# library/perl-business-issn

- Upstream: https://github.com/briandfoy/business-issn
- Releases: https://metacpan.org/dist/Business-ISSN
- Source: CPAN (`www.cpan.org`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-modules.html#perl-business-issn

## Build

MakeMaker writes `$DESTDIR` into the `.packlist`; an inline Python script
(hence `devel/python` in the toolchain) strips the prefix and checks every
entry against the staged files.

## Tests

`make test TEST_VERBOSE=1` runs the module's suite.

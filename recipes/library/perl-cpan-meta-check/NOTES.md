# library/perl-cpan-meta-check

- Upstream: https://metacpan.org/dist/CPAN-Meta-Check
- Releases: https://metacpan.org/dist/CPAN-Meta-Check
- Source: CPAN (`cpan.metacpan.org`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-cpan-meta-check

## Build

MakeMaker writes `$DESTDIR` into the `.packlist`; an inline Python script
(hence `devel/python` in the toolchain) strips the prefix and checks every
entry against the staged files.

## Tests

`make test TEST_VERBOSE=1` runs the module's suite.

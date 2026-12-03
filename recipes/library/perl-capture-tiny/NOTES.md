# library/perl-capture-tiny

- Upstream: https://github.com/dagolden/Capture-Tiny
- Releases: https://metacpan.org/dist/Capture-Tiny
- Source: CPAN (`cpan.metacpan.org`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-capture-tiny

## Build

MakeMaker writes `$DESTDIR` into the `.packlist`; an inline Python script
(hence `devel/python` in the toolchain) strips the prefix and checks every
entry against the staged files.

## Tests

`make test` runs the module's suite.

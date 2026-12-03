# library/perl-class-tiny

- Upstream: https://github.com/dagolden/Class-Tiny
- Releases: https://metacpan.org/dist/Class-Tiny
- Source: CPAN (`cpan.metacpan.org`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-class-tiny

## Build

MakeMaker writes `$DESTDIR` into the `.packlist`; an inline Python script
(hence `devel/python` in the toolchain) strips the prefix and checks every
entry against the staged files.

## Tests

`make test` runs the module's suite.

# library/perl-specio

- Upstream: https://metacpan.org/release/Specio
- Releases: https://metacpan.org/dist/Specio
- Source: CPAN, from the author's directory on `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-specio

## Build

`Makefile.PL` runs with `MAN3EXT=3pm`, so the manual pages are named
`*.3pm`, apart from the manuals of dual-life modules in Perl's core. `make
install` sets `SITEARCHEXP` inside `$DESTDIR`, so ExtUtils::Install reads
no older `.packlist` from the build root. Both come from canopa-linux's
script.

The toolchain requests `library/perl-module-implementation`, which
canopa-linux's recorded build requirements missed: it is a runtime
requirement in `package.kdl`, and the build failed without it.

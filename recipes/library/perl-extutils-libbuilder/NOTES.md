# library/perl-extutils-libbuilder

- Upstream: https://metacpan.org/release/ExtUtils-LibBuilder
- Releases: https://metacpan.org/dist/ExtUtils-LibBuilder
- Source: CPAN, the author's directory `authors/id/A/AM/AMBS/` on
  `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-extutils-libbuilder

## Build

The tarball has no license file; its `README` carries the copyright and
license statement, so the script installs it as the license text.

It builds with `Build.PL`, so the toolchain requests
`perl-module-build`.

The manifest also requires GCC, binutils, make, bash and coreutils, the
tools ExtUtils::LibBuilder runs to compile and link C libraries for the
modules that use it.

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

# library/perl-module-build-tiny

- Upstream: https://metacpan.org/release/Module-Build-Tiny
- Releases: https://metacpan.org/dist/Module-Build-Tiny
- Source: CPAN, the author's directory `authors/id/L/LE/LEONT/` on
  `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-module-build-tiny

## Build

`Build.PL` loads the module's own dependencies from the toolchain:
`perl-extutils-config`, `perl-extutils-helpers` and
`perl-extutils-installpaths`. The manifest also requires GCC, binutils,
make, bash and coreutils, the tools Module::Build::Tiny runs to compile
a distribution's XS code.

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

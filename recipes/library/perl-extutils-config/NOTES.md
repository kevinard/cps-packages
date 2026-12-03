# library/perl-extutils-config

- Upstream: https://metacpan.org/release/ExtUtils-Config
- Releases: https://metacpan.org/dist/ExtUtils-Config
- Source: CPAN, the author's directory `authors/id/L/LE/LEONT/` on
  `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-extutils-config

## Build

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

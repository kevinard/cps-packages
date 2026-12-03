# library/perl-exception-class

- Upstream: https://metacpan.org/release/Exception-Class
- Releases: https://metacpan.org/dist/Exception-Class
- Source: CPAN, the author's directory `authors/id/D/DR/DROLSKY/` on
  `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-exception-class

## Build

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

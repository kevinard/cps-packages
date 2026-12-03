# library/perl-io-html

- Upstream: https://metacpan.org/release/IO-HTML
- Releases: https://metacpan.org/dist/IO-HTML
- Source: CPAN, the author's directory `authors/id/C/CJ/CJM/` on
  `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-io-html

## Build

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

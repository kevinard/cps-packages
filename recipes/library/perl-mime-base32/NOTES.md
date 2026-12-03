# library/perl-mime-base32

- Upstream: https://metacpan.org/release/MIME-Base32
- Releases: https://metacpan.org/dist/MIME-Base32
- Source: CPAN, the author's directory `authors/id/R/RE/REHSACK/` on
  `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-mime-base32

## Build

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

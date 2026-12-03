# library/perl-file-sharedir

- Upstream: https://metacpan.org/release/File-ShareDir
- Releases: https://metacpan.org/dist/File-ShareDir
- Source: CPAN, the author's directory `authors/id/R/RE/REHSACK/` on
  `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-file-sharedir

## Build

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

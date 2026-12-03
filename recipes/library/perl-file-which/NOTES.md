# library/perl-file-which

- Upstream: https://metacpan.org/pod/File::Which
- Releases: https://metacpan.org/dist/File-Which
- Source: CPAN, the author's directory `authors/id/P/PL/PLICEASE/` on
  `www.cpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-modules.html#perl-file-which

## Build

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

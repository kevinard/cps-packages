# library/perl-file-chdir

- Upstream: https://github.com/dagolden/File-chdir
- Releases: https://metacpan.org/dist/File-chdir
- Source: CPAN, the author's directory `authors/id/D/DA/DAGOLDEN/` on
  `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-file-chdir

## Build

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

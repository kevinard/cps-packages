# library/perl-file-slurper

- Upstream: https://metacpan.org/release/File-Slurper
- Releases: https://metacpan.org/dist/File-Slurper
- Source: CPAN, the author's directory `authors/id/L/LE/LEONT/` on
  `www.cpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-modules.html#perl-file-slurper

## Build

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

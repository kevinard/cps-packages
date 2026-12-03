# library/perl-ipc-run3

- Upstream: https://metacpan.org/release/IPC-Run3
- Releases: https://metacpan.org/dist/IPC-Run3
- Source: CPAN, the author's directory `authors/id/R/RJ/RJBS/` on
  `www.cpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-modules.html#perl-ipc-run3

## Build

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

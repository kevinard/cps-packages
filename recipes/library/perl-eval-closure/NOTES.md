# library/perl-eval-closure

- Upstream: https://metacpan.org/release/Eval-Closure
- Releases: https://metacpan.org/dist/Eval-Closure
- Source: CPAN, the author's directory `authors/id/D/DO/DOY/` on
  `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-eval-closure

## Build

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

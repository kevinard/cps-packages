# library/perl-list-moreutils-xs

- Upstream: https://metacpan.org/release/List-MoreUtils-XS
- Releases: https://metacpan.org/dist/List-MoreUtils-XS
- Source: CPAN, the author's directory `authors/id/R/RE/REHSACK/` on
  `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-list-moreutils-xs

## Build

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

## Workarounds

The installer writes the compiled `.so` modules read-only, and CPS
strips them in place, so the script makes them writable with
`chmod u+w`.

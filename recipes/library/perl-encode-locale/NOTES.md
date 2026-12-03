# library/perl-encode-locale

- Upstream: https://metacpan.org/release/Encode-Locale
- Releases: https://metacpan.org/dist/Encode-Locale
- Source: CPAN, the author's directory `authors/id/G/GA/GAAS/` on
  `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-encode-locale

## Build

The tarball has no license file; its `README` carries the copyright and
license statement, so the script installs it as the license text.

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

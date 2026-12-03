# library/perl-html-tagset

- Upstream: https://github.com/petdance/html-tagset
- Releases: https://metacpan.org/dist/HTML-Tagset
- Source: CPAN, the author's directory `authors/id/P/PE/PETDANCE/` on
  `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-html-tagset

## Build

`Makefile.PL` runs with `MAN3EXT=3pm`, so the manual pages are `*.3pm`,
distinct from the `*.3` pages of Perl's core modules, which a dual-life
module would otherwise collide with.

The tarball has no license file; its `README.md` carries the copyright
and license statement, so the script installs it as the license text.

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

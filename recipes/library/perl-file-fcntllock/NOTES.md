# library/perl-file-fcntllock

- Upstream: https://metacpan.org/release/File-FcntlLock
- Releases: https://metacpan.org/dist/File-FcntlLock
- Source: CPAN, the author's directory `authors/id/J/JT/JTT/` on
  `www.cpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-modules.html#perl-file-fcntllock

## Build

`Makefile.PL` runs with `MAN3EXT=3pm`, so the manual pages are `*.3pm`,
distinct from the `*.3` pages of Perl's core modules, which a dual-life
module would otherwise collide with.

The tarball has no license file; its `README` carries the copyright and
license statement, so the script installs it as the license text.

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

## Workarounds

The installer writes the compiled `.so` modules read-only, and CPS
strips them in place, so the script makes them writable with
`chmod u+w`.

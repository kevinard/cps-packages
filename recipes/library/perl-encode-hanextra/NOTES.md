# library/perl-encode-hanextra

- Upstream: https://metacpan.org/release/Encode-HanExtra
- Releases: https://metacpan.org/dist/Encode-HanExtra
- Source: CPAN, the author's directory `authors/id/A/AU/AUDREYT/` on
  `www.cpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-modules.html#perl-encode-hanextra

## Build

`perl -I. Makefile.PL` puts the source root on `@INC` for distributions
that bundle an old Module::Install backend in `inc/`. `MAN3EXT=3pm`
keeps the module's manual pages distinct from those of the dual-life
modules in Perl's core. `make install` sets `SITEARCHEXP` inside
`$DESTDIR`, so MakeMaker reads earlier installation records only from
the fresh staging tree.

The tarball has no license file; its `README` carries the copyright and
license statement, so the script installs it as the license text. The
license is MIT.

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

## Workarounds

The installer writes the compiled `.so` modules read-only, and CPS
strips them in place, so the script makes them writable with
`chmod u+w`.

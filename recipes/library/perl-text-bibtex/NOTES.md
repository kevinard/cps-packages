# library/perl-text-bibtex

- Upstream: https://metacpan.org/release/Text-BibTeX
- Releases: https://metacpan.org/dist/Text-BibTeX
- Source: CPAN, from the author's directory on `www.cpan.org`.
- Source: `LGPL-2.0-text-bibtex.txt`, the LGPL 2.0 text from
  `ftp.gnu.org/gnu/Licenses/`, with `www.gnu.org` as the second URL. The
  btparse code is LGPL-2.0-or-later, and the tarball ships only the GPL-2
  `src/COPYING`. An interim revision pinned SPDX's reflowed
  `LGPL-2.0-only.txt` while www.gnu.org was unreachable; the recipe went
  back to GNU's text under the official-source rule.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-modules.html#perl-text-bibtex

## Build

`Build.PL` runs with `--config man3ext=3pm`, so the manual pages are
`*.3pm`, distinct from the `*.3` pages of Perl's core modules, which a
dual-life module would otherwise collide with.

The version is the BLFS development book's (r13.1-712), newer than the
13.1 page above; see `docs/blfs-migration.md`.

1.00 compiles btparse (now in `src/`) straight into the XS module and no
longer ships `btparse/progs` (`args.c` was the GPL-2.0-or-later part) or
the `biblex`, `bibparse` and `dumpnames` programs, so the manifest's
license dropped GPL-2.0-or-later. Besides the LGPL text, the script
installs the files that carry the license statements:
`lib/Text/BibTeX.pm`, `src/doc/btparse.pod` and `src/btparse.h`.

The toolchain requests `library/perl-module-build` for `Build.PL`,
`library/perl-capture-tiny` for four tests, and `devel/python` for the
script's `.packlist` rewrite. canopa-linux's 0.91 build also needed
Config::AutoConf, ExtUtils::LibBuilder and libbfd; 1.00 uses none of them.
The package ships no programs, only the XS module, so the manifest does
not require `system/glibc`.

## Workarounds

The installer writes the XS module's `.so` read-only, and CPS strips
binaries in place, so the script makes the installed `.so` files writable
(`chmod u+w`).

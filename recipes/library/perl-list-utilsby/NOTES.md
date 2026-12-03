# library/perl-list-utilsby

- Upstream: https://metacpan.org/release/List-UtilsBy
- Releases: https://metacpan.org/dist/List-UtilsBy
- Source: CPAN, the author's directory `authors/id/P/PE/PEVANS/` on
  `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-list-utilsby

## Build

`Makefile.PL` runs with `MAN3EXT=3pm`, so the manual pages are `*.3pm`,
distinct from the `*.3` pages of Perl's core modules, which a dual-life
module would otherwise collide with.

Upstream's `META.json` names Module::Build as its configure requirement,
and a dependency scan of the perl drafts flagged it as missing. The
tarball also ships a `Makefile.PL`, which the recipe runs, so the
toolchain does not need `perl-module-build`.

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

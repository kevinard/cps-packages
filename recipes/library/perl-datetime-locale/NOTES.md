# library/perl-datetime-locale

- Upstream: https://metacpan.org/release/DateTime-Locale
- Releases: https://metacpan.org/dist/DateTime-Locale
- Source: CPAN, the author's directory `authors/id/D/DR/DROLSKY/` on
  `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-datetime-locale

## Build

`perl -I. Makefile.PL` puts the source root on `@INC` for distributions
that bundle an old Module::Install backend in `inc/`; this tarball has
no `inc/` directory. `MAN3EXT=3pm` keeps the module's manual pages
distinct from those of the dual-life modules in Perl's core.
`make install` sets `SITEARCHEXP` inside `$DESTDIR`, so MakeMaker reads
earlier installation records only from the fresh staging tree.

The locale data comes from Unicode CLDR, so the script also installs
`LICENSE.cldr`; the manifest's license adds `Unicode-DFS-2015`.

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

## Tests

The toolchain requests the upstream test requirements
`perl-test2-plugin-nowarnings`, `perl-cpan-meta-check` and
`perl-ipc-system-simple`, plus `perl-test-file-sharedir`, which the
tests use to find the `share` directory before installation.

A dependency scan of the perl drafts added `perl-specio` and
`perl-test2-plugin-nowarnings`: the package requires Specio at runtime,
but the toolchain did not provide it, so the tests could not load the
module.

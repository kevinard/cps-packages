# library/perl-libwww-perl

- Upstream: https://github.com/libwww-perl/libwww-perl
- Releases: https://metacpan.org/dist/libwww-perl
- Source: CPAN, the author's directory `authors/id/O/OA/OALDERS/` on
  `www.cpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-modules.html#perl-libwww-perl

## Build

`perl -I. Makefile.PL` puts the source root on `@INC` for distributions
that bundle an old Module::Install backend in `inc/`; this tarball has
no `inc/` directory. `MAN3EXT=3pm` keeps the module's manual pages
distinct from those of the dual-life modules in Perl's core.
`make install` sets `SITEARCHEXP` inside `$DESTDIR`, so MakeMaker reads
earlier installation records only from the fresh staging tree.

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

## Tests

The `t/local` and `t/robot` tests run an HTTP server on 127.0.0.1, so
the recipe allows `socket:inet`. A scan of the perl drafts' tests for
socket use added it.

The toolchain requests the upstream test requirements
`perl-http-cookiejar` (HTTP::CookieJar::LWP), `perl-http-daemon`,
`perl-test-fatal`, `perl-test-needs` and `perl-test-requiresinternet`.
Tests that need the internet use Test::RequiresInternet, which skips
them when no network is reachable, as in the sandbox.

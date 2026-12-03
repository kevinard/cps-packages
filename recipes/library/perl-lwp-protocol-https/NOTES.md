# library/perl-lwp-protocol-https

- Upstream: https://github.com/libwww-perl/LWP-Protocol-https
- Releases: https://metacpan.org/dist/LWP-Protocol-https
- Source: CPAN, the author's directory `authors/id/O/OA/OALDERS/` on
  `www.cpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-modules.html#perl-lwp-protocol-https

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

`t/https_proxy.t` runs a proxy on 127.0.0.1, so the recipe allows
`socket:inet`. The toolchain requests `perl-test-needs`, an upstream
test requirement. A scan of the perl drafts' tests for socket use and
missing dependencies added both.

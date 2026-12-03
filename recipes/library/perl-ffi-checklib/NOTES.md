# library/perl-ffi-checklib

- Upstream: https://metacpan.org/pod/FFI::CheckLib
- Releases: https://metacpan.org/dist/FFI-CheckLib
- Source: CPAN, the author's directory `authors/id/P/PL/PLICEASE/` on
  `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-ffi-checklib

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

The tests use Test2::V0, which the toolchain gets from
`perl-test-simple`, and a helper in `t/lib` uses Capture::Tiny
(`perl-capture-tiny`).

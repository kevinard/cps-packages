# library/perl-mime-charset

- Upstream: https://metacpan.org/release/MIME-Charset
- Releases: https://metacpan.org/dist/MIME-Charset
- Source: CPAN, the author's directory `authors/id/N/NE/NEZUMI/` on
  `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-mime-charset

## Build

`perl -I. Makefile.PL` puts the source root on `@INC` for distributions
that bundle an old Module::Install backend in `inc/`. `MAN3EXT=3pm`
keeps the module's manual pages distinct from those of the dual-life
modules in Perl's core. `make install` sets `SITEARCHEXP` inside
`$DESTDIR`, so MakeMaker reads earlier installation records only from
the fresh staging tree.

The toolchain requests `perl-encode-eucjpascii`, `perl-encode-hanextra`
and `perl-encode-jis2k`. MIME::Charset uses these encodings when they
are installed, and `t/05jp.t` skips without Encode::EUCJPASCII. The
package does not require them at runtime.

The installer writes `.packlist` entries with the `$DESTDIR` prefix. A
Python step rewrites them to the installed paths and checks that each
listed file is in the payload, which is why the toolchain requests
`devel/python`.

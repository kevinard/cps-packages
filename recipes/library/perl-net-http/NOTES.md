# library/perl-net-http

- Upstream: https://github.com/libwww-perl/Net-HTTP
- Releases: https://metacpan.org/dist/Net-HTTP
- Source: CPAN, from the author's directory on `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-net-http

## Build

`Makefile.PL` runs with `MAN3EXT=3pm`, so the manual pages are named
`*.3pm`, apart from the manuals of dual-life modules in Perl's core. `make
install` sets `SITEARCHEXP` inside `$DESTDIR`, so ExtUtils::Install reads
no older `.packlist` from the build root. Both come from canopa-linux's
script.

## Tests

The sandbox allows `socket:inet`: `t/http-nb.t` talks HTTP to a listener
on 127.0.0.1.

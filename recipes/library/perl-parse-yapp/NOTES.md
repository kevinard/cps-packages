# library/perl-parse-yapp

- Upstream: https://metacpan.org/release/Parse-Yapp
- Releases: https://metacpan.org/dist/Parse-Yapp
- Source: CPAN, from the author's directory on `www.cpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-modules.html#perl-parse-yapp

## Build

`Makefile.PL` runs with `MAN3EXT=3pm`, so the manual pages are `*.3pm`,
distinct from the `*.3` pages of Perl's core modules, which a dual-life
module would otherwise collide with.

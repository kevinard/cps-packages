# library/perl-mro-compat

- Upstream: https://metacpan.org/release/MRO-Compat
- Releases: https://metacpan.org/dist/MRO-Compat
- Source: CPAN, from the author's directory on `cpan.metacpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-deps.html#perl-mro-compat

## Build

`Makefile.PL` runs with `MAN3EXT=3pm`, so the manual pages are `*.3pm`,
distinct from the `*.3` pages of Perl's core modules, which a dual-life
module would otherwise collide with.

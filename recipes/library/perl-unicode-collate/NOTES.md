# library/perl-unicode-collate

- Upstream: https://metacpan.org/release/Unicode-Collate
- Releases: https://metacpan.org/dist/Unicode-Collate
- Source: CPAN, from the author's directory on `www.cpan.org`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-modules.html#perl-unicode-collate

## Build

Unicode::Collate is also part of Perl's core. This package installs the
CPAN release as a site module; `MAN3EXT=3pm` keeps its manuals apart from
core's, and `SITEARCHEXP` inside `$DESTDIR` stops ExtUtils::Install from
merging an older `.packlist` from the build root, which would keep stale
manuals. Both come from canopa-linux's script.

## Workarounds

The installer writes the XS module's `.so` read-only, and CPS strips
binaries in place, so the script makes the installed `.so` files writable
(`chmod u+w`).

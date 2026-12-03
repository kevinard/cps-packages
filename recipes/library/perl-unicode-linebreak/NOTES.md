# library/perl-unicode-linebreak

- Upstream: https://metacpan.org/release/Unicode-LineBreak
- Releases: https://metacpan.org/dist/Unicode-LineBreak
- Source: CPAN, from the author's directory on `www.cpan.org`.
- Source: `LineBreakTest.txt` and `GraphemeBreakTest.txt` of Unicode 8.0.0
  from `www.unicode.org/Public/8.0.0/ucd/auxiliary/`, the Unicode version
  of the bundled sombok (`sombok/UNICODE`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/perl-modules.html#perl-unicode-linebreak

## Build

`Makefile.PL` runs with `MAN3EXT=3pm`, so the manual pages are named
`*.3pm`, apart from the manuals of dual-life modules in Perl's core. `make
install` sets `SITEARCHEXP` inside `$DESTDIR`, so ExtUtils::Install reads
no older `.packlist` from the build root. Both come from canopa-linux's
script.

`Makefile.PL` warns when `wget` is missing, but the Makefile uses it only
in its `copy_unidata` target, which runs when making a distribution. The
toolchain does not request `apps/wget`, which canopa-linux had recorded.

The module and the bundled sombok library are both under "the same terms
as Perl itself" (`Artistic-1.0-Perl OR GPL-1.0-or-later`). Besides
`ARTISTIC`, which the license loop finds, the script installs `README`
(which states those terms), `GPL`, and sombok's `README`, `COPYING` and
`ARTISTIC` under `usr/share/licenses/perl-unicode-linebreak/`.

## Tests

`t/00LineBreakTest.t` and `t/00GraphemeBreakTest.t` skip unless
`test-data/` holds the Unicode test files, which the tarball does not
ship. The script copies the pinned files there.

## Workarounds

The installer writes the XS module's `.so` read-only, and CPS strips
binaries in place, so the script makes the installed `.so` files writable
(`chmod u+w`).

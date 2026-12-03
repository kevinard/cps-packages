# devel/texinfo

- Upstream: https://www.gnu.org/software/texinfo/
- Releases: https://ftp.gnu.org/gnu/texinfo/
- Source: ftp.gnu.org.
- Book: LFS 13.1-systemd, section 8.73 (`docs/lfs-packages.tsv`)

## Build

Texinfo's XS modules link Perl's private `libperl.so` in
`/usr/lib/perl5/*/core_perl/CORE`, outside the standard library
directories, so CPS cannot infer which package provides it. A `sed` on
`tta/configure` links it by full path, giving a path-named `DT_NEEDED`
entry, and the manifest requires `devel/perl` explicitly.

As LFS does, `install-tex` installs the TeX support files under
`/usr/share/texmf`.

## Tests

`make check` runs the upstream suite.

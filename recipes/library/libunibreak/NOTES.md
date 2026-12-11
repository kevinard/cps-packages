# library/libunibreak

- Upstream: https://github.com/adah1972/libunibreak
- Releases: https://github.com/adah1972/libunibreak/releases
- Source: the GitHub release tarball, which has a generated `configure`
  (Arch uses the tag archive and runs `./bootstrap`).
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libunibreak

## Build

`--disable-static`; Arch deletes the static library after installing.
Kept at 7.0, the version the laptop runs; 8.0.1 is out.

## Tests

`make check` runs the Unicode conformance tests on the
`LineBreakTest.txt`, `WordBreakTest.txt` and `GraphemeBreakTest.txt`
files the tarball ships. Nothing is skipped.

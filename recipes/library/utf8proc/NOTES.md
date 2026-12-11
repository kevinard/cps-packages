# library/utf8proc

- Upstream: https://github.com/JuliaStrings/utf8proc
- Releases: https://github.com/JuliaStrings/utf8proc/releases
- Source: GitHub's archive of the tag, plus three Unicode 18.0.0 data
  files from unicode.org for the tests.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libutf8proc

## Build

Upstream's Makefile, which installs the shared library
(`libutf8proc.so.3`), `utf8proc.h` and `libutf8proc.pc` (Arch uses CMake
and writes its own `.pc` file). The static library is removed.

## Tests

`make check` runs the conformance tests. It downloads
`NormalizationTest.txt` and `GraphemeBreakTest.txt` from unicode.org and
extracts the Uppercase and Lowercase sections of
`DerivedCoreProperties.txt` with Julia; the recipe pins those files as
sources and extracts the sections with `awk`. Its
`test_install_uninstall` step installs into a scratch prefix, so it runs
without `DESTDIR`.

## License

`LICENSE.md`: MIT for the code, the Unicode license for the data tables.

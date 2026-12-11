# library/mpg123

- Upstream: https://mpg123.de/
- Releases: https://mpg123.de/download/
- Source: the project's download directory.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/mpg123

## Build

Configured as Arch does (`--enable-int-quality`), with the ALSA,
PulseAudio and OSS output modules. Arch's SDL and JACK modules are left
out: SDL is only a fallback output, and the tree has no JACK library
apart from PipeWire's, which builds later.

`library/mpg123` holds the three libraries and the output modules under
`/usr/lib/mpg123`; `apps/mpg123` holds `mpg123`, `out123`,
`mpg123-id3dump`, `mpg123-strip`, Arch's extra `conplay` script and the
man pages.

## Tests

`make check` runs the unit tests in `src/tests`.

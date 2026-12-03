# apps/vorbis-tools

- Upstream: https://xiph.org/vorbis/ (repository:
  https://gitlab.xiph.org/xiph/vorbis-tools)
- Releases: https://downloads.xiph.org/releases/vorbis/
- Source: Xiph.Org's download server.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/vorbistools.html

## Build

`--enable-vcut` follows the book.

## Tests

Upstream has a suite that is not run yet: `make check` runs
`tests/test-enc-dec`, which round-trips silence through `oggenc`,
`oggdec`, `vorbiscomment` and `ogginfo`.

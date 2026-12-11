# library/libtheora

- Upstream: https://www.theora.org/ (repository: https://gitlab.xiph.org/xiph/theora)
- Releases: https://downloads.xiph.org/releases/theora/
- Source: Xiph.Org's release server.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libtheora

## Build

`--disable-static --disable-examples`: the examples are not installed,
and they would pull in SDL, libpng and libvorbis only to be built. The
tarball already holds the Doxygen API reference, which `make install`
copies into `/usr/share/doc/libtheora` with the spec texts.

## Tests

`make check` runs the encoder and decoder tests. Nothing is skipped.

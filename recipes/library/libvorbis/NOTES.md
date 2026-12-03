# library/libvorbis

- Upstream: https://xiph.org/vorbis/
- Releases: https://downloads.xiph.org/releases/vorbis/
- Source: Xiph.Org's download server.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/libvorbis.html

## Tests

`make -j1 check` runs. In parallel, the test directory rebuilds its
objects twice and races; the book also runs the tests with `-j1`.

# library/libnl

- Upstream: https://github.com/thom311/libnl
- Releases: https://github.com/thom311/libnl/releases
- Source: the GitHub release assets: the source and the API documentation
  tarball.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/basicnet/libnl.html

## Build

The build needs `devel/bison` and `devel/flex`. As the book does, the
script unpacks the documentation tarball into
`usr/share/doc/libnl-3.12.0`. The recipe publishes `library/libnl` (the
libraries, headers, documentation, and the configuration in `/etc/libnl`,
preserved on upgrade) and `system/libnl-tools` (the `nl-*` and `genl-*`
tools and their man pages).

## Tests

`make check` runs.

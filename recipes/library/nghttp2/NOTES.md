# library/nghttp2

- Upstream: https://nghttp2.org/ and https://github.com/nghttp2/nghttp2
- Releases: https://github.com/nghttp2/nghttp2/releases
- Source: the project's GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/basicnet/nghttp2.html

## Build

`--enable-lib-only`, the book's library-only build: only the
applications use libxml2 and the other optional dependencies.

## Tests

`make check` runs upstream's suite.

# library/libjpeg

- Upstream: https://libjpeg-turbo.org/ and https://github.com/libjpeg-turbo/libjpeg-turbo
- Releases: https://github.com/libjpeg-turbo/libjpeg-turbo/releases
- Source: the GitHub release asset (libjpeg-turbo, which the book uses for
  libjpeg).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libjpeg.html

## Build

The CMake options are the book's: no static library, libraries in
`/usr/lib`, no install RPATH. `devel/nasm` builds the SIMD code. The
recipe publishes `library/libjpeg` (the libraries, headers and
documentation) and `apps/libjpeg-tools` (`cjpeg`, `djpeg`, `jpegtran`
and the other tools, with their man pages).

## Tests

`make test` runs.

# library/libwebp

- Upstream: https://developers.google.com/speed/webp and
  https://chromium.googlesource.com/webm/libwebp
- Releases: https://storage.googleapis.com/downloads.webmproject.org/releases/webp/index.html
- Source: the WebM project's release bucket on storage.googleapis.com,
  which is where upstream publishes libwebp.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libwebp.html

## Build

As the book does, the mux, demux, decoder-only and extras libraries are
enabled, with `--enable-swap-16bit-csp`. The recipe publishes
`library/libwebp` (the libraries and headers) and `apps/libwebp-tools`
(`cwebp`, `dwebp`, `img2webp`, `webpmux` and the other tools, with their
man pages). It makes every installed directory mode 755; the reason is
not recorded.

## Tests

None run: the book says the package has no test suite.

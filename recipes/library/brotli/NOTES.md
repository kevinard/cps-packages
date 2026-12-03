# library/brotli

- Upstream: https://github.com/google/brotli
- Releases: https://github.com/google/brotli/tags
- Source: GitHub's archive of the `v1.2.1` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/brotli.html#brotli

## Build

The recipe publishes `library/brotli` (the libraries, headers and section
3 man pages) and `apps/brotli` (the `brotli` program and its man page).
The optional Python binding is not built; canopa-linux left it waiting on
its pytest dependencies.

## Tests

`ninja test` runs the upstream suite.

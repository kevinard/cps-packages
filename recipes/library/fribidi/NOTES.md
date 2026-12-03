# library/fribidi

- Upstream: https://github.com/fribidi/fribidi
- Releases: https://github.com/fribidi/fribidi/releases
- Source: the project's GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/fribidi.html#fribidi

## Build

The recipe publishes `library/fribidi` (the library, headers and section
3 man pages) and `apps/fribidi` (the `fribidi` tool).

## Tests

`ninja test` runs the upstream suite.

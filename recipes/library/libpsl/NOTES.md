# library/libpsl

- Upstream: https://github.com/rockdaboot/libpsl
- Releases: https://github.com/rockdaboot/libpsl/releases
- Source: the GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/basicnet/libpsl.html
  (the header names no page)

## Build

The recipe publishes `library/libpsl` (the library and header) and
`apps/libpsl-tools` (`psl` and its man page).

## Tests

`ninja test` runs.

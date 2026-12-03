# library/zstd

- Upstream: https://facebook.github.io/zstd/ and https://github.com/facebook/zstd
- Releases: https://github.com/facebook/zstd/releases
- Source: the `zstd-1.5.7.tar.gz` asset of the GitHub release.
- Book: LFS 13.1-systemd, section 8.10 (Zstd)

The recipe publishes `library/zstd` (libzstd, headers, manual pages) and
`system/zstd` (the tools).

## Patches

- `0001-elf-test-diagnostic.patch`: the test targets print the format of
  the test binary with `file` before running. `file`'s library links
  zstd, so it is not available while zstd bootstraps; the patch uses
  `readelf -h` instead. All compression and CLI checks stay enabled.
  Local, not submitted upstream.

## Build

Zstd is part of the compiler loop (`build/base`'s runtime closure), so it
requests `build/base` and `devel/python` (for the CLI tests) with
`bootstrap=#true`; see `docs/bootstrap.md`. zlib, xz and lz4 add gzip,
xz and lz4 format support to the `zstd` tool. The static `libzstd.a` is
removed, as the book does.

## Tests

`make check` runs the upstream suite.

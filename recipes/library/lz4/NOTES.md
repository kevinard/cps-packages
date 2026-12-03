# library/lz4

- Upstream: https://lz4.org/ and https://github.com/lz4/lz4
- Releases: https://github.com/lz4/lz4/releases
- Source: the project's GitHub release asset.
- Book: https://www.linuxfromscratch.org/lfs/view/13.1-systemd/chapter08/lz4.html

The recipe follows the LFS development book's LZ4 1.11.1
(docs/lfs-migration.md).

## Build

- LZ4 is in the compiler loop (the runtime closure of `build/base`), so
  it requests `build/base` and `devel/python` with `bootstrap=#true`; see
  docs/bootstrap.md.
- `BUILD_STATIC=no`: no static library.
- Two packages: `library/lz4` (library, headers, `.pc` file and
  license) and `system/lz4` (the programs and their manual pages).

## Tests

`make -j1 check`, serial as the book runs it.

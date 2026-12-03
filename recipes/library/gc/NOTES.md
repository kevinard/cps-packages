# library/gc

- Upstream: https://www.hboehm.info/gc/ (repository: https://github.com/bdwgc/bdwgc)
- Releases: https://github.com/bdwgc/bdwgc/releases
- Source: the project's GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/gc.html#gc

## Build

As the book does, the C++ interface is enabled (`--enable-cplusplus`)
and `doc/gc.man` is installed as `gc_malloc.3`.

## Tests

`make check` runs the upstream suite.

## License

The collector's notice in `README.md` is Boehm-GC. The installed
`gc_allocator.h` carries SGI's and HP's HPND-sell-variant notices.

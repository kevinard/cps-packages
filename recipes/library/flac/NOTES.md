# library/flac

- Upstream: https://xiph.org/flac/ (repository: https://github.com/xiph/flac)
- Releases: https://github.com/xiph/flac/releases
- Source: the project's GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/flac.html#flac

## Build

The recipe publishes `library/flac` (`libFLAC`, `libFLAC++`, headers,
`libFLAC.m4` and docs) and `apps/flac` (`flac`, `metaflac` and their man
pages).

## Tests

`make check` runs the upstream suite with `--disable-thorough-tests`, as
the book configures it.

# library/libmagic

- Upstream: https://www.darwinsys.com/file/ (File)
- Releases: https://astron.com/pub/file/
- Source: the project's download server, astron.com.
- Book: LFS 13.1-systemd, section 8.11 (`docs/lfs-packages.tsv`)

## Build

The recipe builds File and publishes `library/libmagic` (the library,
header, magic database and man pages) and `system/file` (the `file`
command).

## Tests

`make check` runs.

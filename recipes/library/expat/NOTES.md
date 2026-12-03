# library/expat

- Upstream: https://libexpat.github.io/ (repository: https://github.com/libexpat/libexpat)
- Releases: https://github.com/libexpat/libexpat/releases
- Source: the project's GitHub release asset.
- Book: LFS 13.1-systemd, section 8.43 (`docs/lfs-packages.tsv`)

The tree takes Expat 2.10.0, newer than the book, for the advisory fixes
recorded in `docs/lfs-migration.md`.

## Build

Configured as LFS does, plus `--without-docbook`, so the build does not
generate the `xmlwf` man page with docbook2x; the reason is not otherwise
recorded.

The recipe publishes `library/expat` (`libexpat`, headers and docs) and
`system/expat-tools` (`xmlwf`).

## Tests

`make check` runs the upstream suite.

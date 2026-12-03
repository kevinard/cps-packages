# devel/flex

- Upstream: https://github.com/westes/flex
- Releases: https://github.com/westes/flex/releases
- Source: the project's GitHub release asset.
- Book: LFS 13.1-systemd, section 8.16 (`docs/lfs-packages.tsv`)

## Build

Flex is part of the compiler loop (`docs/bootstrap.md`), so it requests
`build/base`, `devel/m4` and `devel/bison` with `bootstrap=#true`.

The recipe publishes `library/libfl` (`libfl` and its header) and
`devel/flex` (the programs). As LFS does, `lex` and `lex.1` are links to
`flex`.

## Tests

`make check` runs the upstream suite.

# apps/less

- Upstream: https://www.greenwoodsoftware.com/less/
- Releases: https://www.greenwoodsoftware.com/less/download.html
- Source: the author's site.
- Book: LFS 13.1-systemd, section 8.45 (`docs/lfs-packages.tsv`)

## Build

`system/zstd` requires `apps/less`, which puts Less in `build/base`'s
runtime closure, the compiler loop. The recipe therefore requests
`build/base` with `bootstrap=#true` (`docs/bootstrap.md`).

## Tests

`make check` runs the upstream tests.

# devel/bc

- Upstream: https://git.gavinhoward.com/gavin/bc
- Releases: https://github.com/gavinhoward/bc/releases
- Source: Gavin Howard's GitHub release asset.
- Book: LFS 13.1-systemd, section 8.15 (`docs/lfs-packages.tsv`)

## Build

`CC='gcc -std=c99'` and `-G -O3 -r` are the book's configure options.

## Tests

`make test` runs the upstream suite.

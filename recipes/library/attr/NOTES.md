# library/attr

- Upstream: https://savannah.nongnu.org/projects/attr/
- Releases: https://download.savannah.gnu.org/releases/attr/
- Source: download-mirror.savannah.gnu.org, Savannah's own download host.
- Book: LFS 13.1-systemd, section 8.26 (`docs/lfs-packages.tsv`)

## Build

attr is part of the compiler loop (`docs/bootstrap.md`), so it requests
`build/base`, `devel/m4` and `devel/perl` with `bootstrap=#true`.

The recipe publishes `library/attr` (`libattr`, headers, docs and
`/etc/xattr.conf`, kept across upgrades with `preserve=#true`) and
`system/attr-tools` (`attr`, `getfattr`, `setfattr`).

## Tests

`make check` runs the upstream suite.

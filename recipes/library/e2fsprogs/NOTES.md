# library/e2fsprogs

- Upstream: https://e2fsprogs.sourceforge.net/
- Releases: https://sourceforge.net/projects/e2fsprogs/files/e2fsprogs/
- Source: the project's SourceForge files.
- Book: LFS 13.1-systemd, section 8.82 (`docs/lfs-packages.tsv`)

## Build

As LFS does, `libblkid`, `libuuid`, `uuidd` and `fsck` are disabled
(util-linux provides them), the static libraries are removed, the
`com_err` info page is generated, and `metadata_csum_seed` is removed
from the default features in `/etc/mke2fs.conf`.

The recipe publishes `library/e2fsprogs` (the libraries, headers and
data) and `system/e2fsprogs` (the tools and `/etc/mke2fs.conf`, kept
across upgrades with `preserve=#true`).

## Tests

`make check` runs the upstream suite and prints every `tests/*.failed`
file when it fails. The sparse-filesystem tests need an 8 TiB logical
per-file limit, which the build worker allows while keeping an 8 GiB
limit on allocated scratch storage (`docs/lfs-migration.md`).

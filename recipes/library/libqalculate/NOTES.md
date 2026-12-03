# library/libqalculate

- Upstream: https://qalculate.github.io/ and https://github.com/Qalculate/libqalculate
- Releases: https://github.com/Qalculate/libqalculate/releases
- Source: the GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libqalculate.html

Version 5.13.1 comes from the BLFS development book; canopa-linux built
5.12.0. The development book also moves ICU to 79, which renames its
libraries, so libqalculate is built against the new ICU
(docs/blfs-migration.md).

## Build

The recipe publishes `library/libqalculate` (the library, headers,
`usr/share/qalculate` data, translations) and `apps/libqalculate-tools`
(`qalc` and its man page).

## Tests

`make check` runs.

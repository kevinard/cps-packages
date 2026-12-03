# system/hwdata

- Upstream: https://github.com/vcrhonek/hwdata
- Releases: https://github.com/vcrhonek/hwdata/tags
- Source: GitHub's archive of the `v0.413` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/hwdata.html#hwdata.
  The version follows the BLFS development book (r13.1-712); see
  `docs/blfs-migration.md`.

## Build

`--disable-blacklist` leaves out hwdata's kernel module blacklist file,
as the book does.

## Tests

None run. Upstream's `make check` validates `pci.ids` with `lspci` and
`check-pci-ids.py`, and lists USB devices in a `podman` container
(skipped with `NO_DOCKER=1`); it is not run yet.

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

`make check` runs with `NO_DOCKER=1`. It parses `pci.ids` with
`lspci` against upstream's `lspci-dump.txt`, checks its sort order with
`check-pci-ids.py`, and checks that every ID file is UTF-8.

- Skipped: the USB check (`check-usb-ids.sh`), which lists USB devices
  in a privileged `podman` container. `NO_DOCKER=1` is upstream's switch
  for it.

`check-pci-ids.py` runs `python`, which Python's install does not
provide, so the script puts a `python` link to `python3` first on
`PATH` for the check.

The toolchain requests `system/pciutils` for `lspci` as a bootstrap
request: pciutils' own build requests `system/hwdata`. hwdata is not in
`staged-recipes.txt`, so it never builds in stage 1, where the request
could be absent; a build without `lspci` fails `make check`.

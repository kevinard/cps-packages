# library/pciutils

- Upstream: https://mj.ucw.cz/sw/pciutils/
- Releases: https://mj.ucw.cz/download/linux/pci/
- Source: the author's download directory.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/pciutils.html#pciutils

## Build

- As the book does, the `Makefile` no longer installs `pci.ids` or
  `update-pciids`: the ID database comes from `system/hwdata`, found
  through `SHAREDIR=/usr/share/hwdata`. `libpci.so` is made executable,
  also as the book does.
- Two packages: `library/pciutils` (`libpci`, headers, sections 5 and 7
  of the manual) and `system/pciutils` (`lspci`, `setpci`, section 8).

## Tests

None: upstream ships no test runner. `tests/` holds sample `lspci` dumps
for manual comparison.

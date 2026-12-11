# library/libblockdev

- Upstream: https://github.com/storaged-project/libblockdev
- Releases: https://github.com/storaged-project/libblockdev/releases
- Source: the release asset of the `3.6.0` tag (`configure` generated).
- Book: https://www.linuxfromscratch.org/blfs/view/systemd/general/libblockdev.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libblockdev

## Build

One package holds the library and all built plugins; Arch splits each
plugin into its own package. udisks2 needs crypto, fs, loop, mdraid,
nvme, part, smart and swap, and the crypto plugin already pulls in
cryptsetup and device-mapper, so splitting saves little. `vfat-resize`
stays with the library because `libbd_fs` runs it; `lvm-cache-stats`
goes to `apps/libblockdev-tools`.

Left out, compared with Arch:

- `--without-escrow`: key escrow needs volume_key, which the tree skips.
- `--without-nvdimm`: no ndctl.
- `--without-lvm_dbus`: the LVM D-Bus plugin talks to lvmdbusd, which is
  not packaged; the plain lvm plugin runs the lvm tools.
- `--without-python3`: the Python GI overrides; nothing uses them.

`/etc/libblockdev/3/conf.d/00-default.cfg` is moved to
`/usr/share/doc/libblockdev`: without configuration files libblockdev
loads its built-in default plugin list.

Requests `library/cryptsetup` and `library/device-mapper` (lvm2 recipe), both
from the core group.

## Tests

Not run: the suite in `tests/` runs through `sudo` on loop devices and
real block devices, and `make check` has no tests of its own.

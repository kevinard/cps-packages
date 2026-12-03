# library/libwacom

- Upstream: https://github.com/linuxwacom/libwacom
- Releases: https://github.com/linuxwacom/libwacom/releases
- Source: the GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libwacom.html

Version 2.20.0 comes from the BLFS development book (see
docs/blfs-migration.md); canopa-linux built 2.19.1.

## Build

The recipe publishes `library/libwacom` (the library, headers and the
tablet database in `usr/share/libwacom`) and `apps/libwacom-tools` (the
`libwacom-*` tools and their man pages).

## Tests

Only the C tests run (`meson test --no-suite not-in-valgrind`): load,
database verification, tablet and stylus validity, and the device
listings. The four pytest files are left out. They need the Python
`libevdev` and `pyudev` modules, which the tree does not package, and
`test_udev_rules` also needs a uinput device, which the sandbox lacks.
With tests enabled, `meson setup` requires those Python modules, so the
script edits `meson.build` to look up Python without them.

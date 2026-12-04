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

`meson test` runs the whole suite: the C tests (load, database
verification, tablet and stylus validity, device listings) and the four
pytest files, which need the Python `libevdev` and `pyudev` modules
(`library/python-libevdev`, `library/python-pyudev`).
Two tests skip themselves:

- `test_udev_rules.py`: its session fixture installs a hwdb file in
  `/etc/udev/hwdb.d`, which the read-only root refuses, and the tests
  need uinput devices and a running udev, which the sandbox lacks.
- `files-in-git`: it compares the data files with `git ls-files`, and
  the release tarball is not a git checkout.

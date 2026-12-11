# library/parted

- Upstream: https://www.gnu.org/software/parted/
- Releases: https://ftp.gnu.org/gnu/parted/
- Source: the GNU mirror redirector, then ftp.gnu.org.
- Book: https://www.linuxfromscratch.org/blfs/view/systemd/postlfs/parted.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/parted

## Build

The recipe publishes `library/parted` (libparted, libparted-fs-resize,
which libblockdev's `vfat-resize` links) and `system/parted` (parted,
partprobe, the info manual and man pages). Configured as Arch does, with
device-mapper support from `library/device-mapper` (core group's lvm2 recipe).

## Tests

`make check` runs the unit tests in `libparted/tests` and the shell tests
in `tests/`, with e2fsprogs and dosfstools to create filesystem fixtures.
The tests that need root or scsi_debug skip themselves.

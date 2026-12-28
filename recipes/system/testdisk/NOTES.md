# system/testdisk

- Upstream: https://www.cgsecurity.org/wiki/TestDisk
- Releases: https://www.cgsecurity.org/wiki/TestDisk_Download
- Source: upstream's own server. There is no signature; the SHA-256 is the one
  Arch pins.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/testdisk

The package has TestDisk, which finds lost partitions and repairs boot sectors,
PhotoRec, which recovers files by their content, and `fidentify`.

## Build

- e2fsprogs and NTFS-3G are linked in, so TestDisk can list and copy files from
  ext2/3/4 and NTFS partitions. `configure` only warns when it misses a library,
  so the script checks `config.h`.
- `--disable-qt`: QPhotoRec, the graphical PhotoRec, needs Qt.
- `--without-jpeg`: libjpeg is in canopa-desktop, which builds on this tree.
  PhotoRec still recovers JPEG files, but it cannot decode them to find where a
  fragmented one breaks.
- `--without-ewf` and `--without-reiserfs`: neither library is packaged.

## Tests

Upstream has none.

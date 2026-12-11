# system/mtools

- Upstream: https://www.gnu.org/software/mtools/
- Releases: https://ftp.gnu.org/gnu/mtools/
- Source: GNU's release tarball, as Arch uses.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/mtools

## Build

CPS uses `mcopy` and `mmd` to populate the FAT EFI System Partition.
The recipe builds without X11 and its remote floppy daemon. The info
index is managed by the image.

## Tests

Upstream ships no self-tests. The recipe formats a FAT32 image and
checks that the staged `mmd` and `mcopy` round-trip a file through
`EFI/Linux`.

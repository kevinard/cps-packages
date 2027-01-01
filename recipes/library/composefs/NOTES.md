# library/composefs

- Upstream: https://github.com/composefs/composefs
- Releases: https://github.com/composefs/composefs/releases
- Source: the project's GitHub release asset.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/composefs

The recipe publishes `library/composefs` (libcomposefs) and
`system/composefs` (`mkcomposefs`, `composefs-info`, `mount.composefs`).
canopa zones uses them for its object stores and mounts (#119).

## Build

- `-Dfuse=disabled`: it builds only `composefs-fuse`, a test helper that is
  never installed.
- `-Dman=disabled`: the pages need go-md2man, which is only in
  cps-packages-extra, and the release does not carry them prebuilt.

## Tests

`meson test` runs upstream's suite. `apps/which`, `devel/python` and
`system/erofs-utils` are in the toolchain for it: it looks for `fsck.erofs`
with `which` and then checks every image it makes. It skips what the
sandbox does not allow: FUSE mounts, whiteout devices and fs-verity.
`tests/integration.sh` mounts images as root, so it does not run.

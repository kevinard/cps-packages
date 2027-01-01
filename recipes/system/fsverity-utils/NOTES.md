# system/fsverity-utils

- Upstream: https://git.kernel.org/pub/scm/fs/fsverity/fsverity-utils.git
- Releases: https://www.kernel.org/pub/linux/kernel/people/ebiggers/fsverity-utils/
- Source: that release directory.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/fsverity-utils

The recipe publishes `system/fsverity-utils`, the `fsverity` command, and
`library/libfsverity`. canopa zones measures and enables fs-verity with
them (#119).

## Build

`USE_SHARED_LIB=1` links the command to the shared library, as Arch does.
The static library is removed. The release carries its man page prebuilt.

## Tests

`make check` tests the library and the `sign` and `digest` commands.
`scripts/run-tests.sh`, which enables verity on files, needs root and an
ext4 or Btrfs filesystem, so it does not run.

# library/libusbmuxd

- Upstream: https://libimobiledevice.org/ (repository: https://github.com/libimobiledevice/libusbmuxd)
- Releases: https://github.com/libimobiledevice/libusbmuxd/releases
- Source: the release tarball on GitHub, which carries a generated
  `configure` (Arch builds the tag from git and runs `autoreconf`).
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libusbmuxd

## Build

Configured as Arch does, with inotify support. Two packages: `library/libusbmuxd` and `apps/libusbmuxd-tools` (`iproxy`, `inetcat`; GPL-2.0-or-later).

## Tests

None: there is no test suite.

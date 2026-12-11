# library/libplist

- Upstream: https://libimobiledevice.org/ (repository: https://github.com/libimobiledevice/libplist)
- Releases: https://github.com/libimobiledevice/libplist/releases
- Source: the release tarball on GitHub, which carries a generated
  `configure` (Arch builds the tag from git and runs `autoreconf`).
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libplist

## Build

Configured as Arch does, without the Cython bindings (`--without-cython`: the tree has no Cython build for them and nothing uses them). Two packages: `library/libplist` (`libplist-2.0` and `libplist++-2.0`) and `apps/libplist-tools` (`plistutil`).

## Tests

`make check` runs the parser and conversion tests.

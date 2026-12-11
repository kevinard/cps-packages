# library/libtatsu

- Upstream: https://libimobiledevice.org/ (repository: https://github.com/libimobiledevice/libtatsu)
- Releases: https://github.com/libimobiledevice/libtatsu/releases
- Source: the release tarball on GitHub, which carries a generated
  `configure` (Arch builds the tag from git and runs `autoreconf`).
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libtatsu

## Build

Configured as Arch does; it talks to Apple's signing server through libcurl.

## Tests

None: there is no test suite.

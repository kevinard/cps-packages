# library/libimobiledevice

- Upstream: https://libimobiledevice.org/ (repository: https://github.com/libimobiledevice/libimobiledevice)
- Releases: https://github.com/libimobiledevice/libimobiledevice/releases
- Source: the release tarball on GitHub, which carries a generated
  `configure` (Arch builds the tag from git and runs `autoreconf`).
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libimobiledevice

## Build

Configured as Arch does, with OpenSSL and readline, without the Cython bindings (`--without-cython`). Arch also builds the Doxygen HTML reference, which needs Doxygen; it is left out. Two packages: `library/libimobiledevice` and `apps/libimobiledevice-tools` (the `idevice*` programs and their man pages; GPL-2.0-or-later).

## Tests

None: there is no test suite.

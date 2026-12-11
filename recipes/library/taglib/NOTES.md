# library/taglib

- Upstream: https://github.com/taglib/taglib
- Releases: https://taglib.org/ (tarballs under https://taglib.org/releases/)
- Source: the project's release directory.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/taglib

## Build

Shared libraries, built against the tree's utfcpp (`devel/utfcpp`)
instead of the bundled copy, as Arch does. `taglib-config` is a
development helper and goes in the `devel` facet.

## Tests

Not run (`BUILD_TESTING=OFF`): the suite needs CppUnit, which is not in
the tree.

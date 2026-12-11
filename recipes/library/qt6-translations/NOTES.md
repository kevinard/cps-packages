# library/qt6-translations

- Upstream: https://www.qt.io/ (repository: https://code.qt.io/qt/qttranslations)
- Releases: https://download.qt.io/official_releases/qt/
- Source: the Qt Company's release server, the module's submodule tarball.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/qt6-translations

## Build

The `.qm` catalogues of Qt's own strings, built with lrelease from
`devel/qt6-tools`. Not required by `library/qt6-base`, unlike Arch: that
would make qt6-base's runtime closure need qt6-tools' build, a cycle for
any toolchain. Images that want translated Qt dialogs install it.

Module builds take the install layout from `library/qt6-base` (Arch's:
`/usr/lib/qt6`, `/usr/include/qt6`, `/usr/share/qt6`). Build tools and
qmake/CMake support files are in the `devel` facet.

## Tests

No test suite.

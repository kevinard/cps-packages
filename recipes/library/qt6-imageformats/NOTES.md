# library/qt6-imageformats

- Upstream: https://www.qt.io/ (repository: https://code.qt.io/qt/qtimageformats)
- Releases: https://download.qt.io/official_releases/qt/
- Source: the Qt Company's release server, the module's submodule tarball.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/qt6-imageformats

## Build

As Arch: JasPer (JPEG 2000), MNG, and the system libtiff and libwebp, with
those features forced on so a missing library fails the configure. The
HEIF plugin needs libheif, which is not used (Arch does not build it).

Module builds take the install layout from `library/qt6-base` (Arch's:
`/usr/lib/qt6`, `/usr/include/qt6`, `/usr/share/qt6`). Build tools and
qmake/CMake support files are in the `devel` facet.

## Tests

ctest runs the module tests offscreen.

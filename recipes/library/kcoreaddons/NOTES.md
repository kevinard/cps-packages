# library/kcoreaddons

- Upstream: https://invent.kde.org/frameworks/kcoreaddons
- Releases: https://download.kde.org/stable/frameworks/
- Source: KDE's release server.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/kcoreaddons

## Build

`KDE_INSTALL_LIBDIR=lib`: ECM installs into `lib64` on a distribution it
does not recognize. Translations are built as Qt `.qm` files, so
`devel/qt6-tools` is in the toolchain. With the QML plugin; without the Python bindings (no PySide6 in the tree).

## Tests

`BUILD_TESTING=ON` (Arch turns it off); ctest runs offscreen on a private
session bus (`system/dbus`). `kformattest` formats relative dates in
other time zones, so `system/tzdata` is in the toolchain. ctest runs with
`LC_ALL=C.UTF-8`: under the sandbox's `C` locale Qt ignores `LANGUAGE`, as
gettext does, and `kpluginmetadatatest` sets `LANGUAGE` to test a language
override.

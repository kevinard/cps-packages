# library/polkit-qt6

- Upstream: https://invent.kde.org/libraries/polkit-qt-1
- Releases: https://download.kde.org/stable/polkit-qt-1/
- Source: KDE's release server.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/polkit-qt (`polkit-qt6`)

## Build

Qt 6 only (`QT_MAJOR_VERSION=6`); Arch also builds a Qt 5 variant that
nothing here uses.

## Tests

Not run: upstream's test (`BUILD_TEST`) talks to polkitd on the system bus.

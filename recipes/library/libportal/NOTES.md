# library/libportal

- Upstream: https://github.com/flatpak/libportal
- Releases: https://github.com/flatpak/libportal/releases
- Source: the release tarball attached to the GitHub release.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libportal

## Build

Arch's split: `library/libportal` (the core library) and the GTK backends
`library/libportal-gtk3` and `library/libportal-gtk4`, each with its
headers, `.pc`, GIR and Vala files. The Qt 5 and Qt 6 backends are off;
the qt group can enable them here (a new manifest each) once Qt is
published. The gi-docgen reference (`-D docs`) is off.

## Tests

`meson test` runs upstream's pytest suite against python-dbusmock portal
mocks; it needs no display.

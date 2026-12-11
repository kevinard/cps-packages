# apps/xdg-desktop-portal-gtk

- Upstream: https://github.com/flatpak/xdg-desktop-portal-gtk
- Releases: https://github.com/flatpak/xdg-desktop-portal-gtk/releases
- Source: the release tarball attached to the GitHub release.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/xdg-desktop-portal-gtk

## Build

Arch's configuration: the Wallpaper portal is off (it needs the GTK 3
gnome-desktop library, which the tree does not build); Settings,
AppChooser and Lockdown are on. Like Arch, the script installs
`gtk-portals.conf` so xdg-desktop-portal uses this backend by default.

## Tests

`meson test` runs; upstream defines no tests.

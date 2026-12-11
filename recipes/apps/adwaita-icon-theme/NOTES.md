# apps/adwaita-icon-theme

- Upstream: https://gitlab.gnome.org/GNOME/adwaita-icon-theme
- Releases: https://download.gnome.org/sources/adwaita-icon-theme/
- Source: GNOME's release server.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/adwaita-icon-theme

## Build

The recipe publishes `apps/adwaita-icon-theme` (the `Adwaita` theme and its
data-only `.pc` file) and `apps/adwaita-cursors` (`Adwaita/cursors`), the
split Arch makes. `meson.build`
requires `gtk-update-icon-cache` but skips it under `DESTDIR`; the icon
cache comes from apps/gtk-update-icon-cache's trigger. A stub on `PATH` satisfies the check, so
the toolchain does not need apps/gtk-update-icon-cache: library/gtk4
builds it and requires this theme, a build cycle. Arch hardlinks
duplicate cursor files; this recipe does not.

## Tests

`meson test` runs; upstream defines no tests.

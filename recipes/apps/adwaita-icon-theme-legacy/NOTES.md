# apps/adwaita-icon-theme-legacy

- Upstream: https://gitlab.gnome.org/GNOME/adwaita-icon-theme-legacy
- Releases: https://download.gnome.org/sources/adwaita-icon-theme-legacy/
- Source: GNOME's release server.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/adwaita-icon-theme-legacy

## Build

Meson copies the `AdwaitaLegacy` theme. Its `meson.build` requires
`gtk-update-icon-cache` but skips it under `DESTDIR`; the icon cache comes
from apps/gtk-update-icon-cache's trigger. A stub on `PATH` satisfies the check, so
the toolchain does not need apps/gtk-update-icon-cache: library/gtk4
builds it and requires this theme, a build cycle. Upstream installs its licenses
into `usr/share/licenses/adwaita-icon-theme`, which apps/adwaita-icon-theme
owns; the script renames that directory (Arch patches `meson.build` for
the same reason, upstream MR 1). Arch also cherry-picks the GNOME
Flashback icons from an unmerged MR; this recipe ships the release as is.

## Tests

`meson test` runs; upstream defines no tests.

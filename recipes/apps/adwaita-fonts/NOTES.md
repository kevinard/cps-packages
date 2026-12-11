# apps/adwaita-fonts

- Upstream: https://gitlab.gnome.org/GNOME/adwaita-fonts
- Releases: https://download.gnome.org/sources/adwaita-fonts/
- Source: GNOME's release server.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/adwaita-fonts

## Build

Meson only copies the prebuilt TTF files to `/usr/share/fonts/Adwaita`.
GTK's `settings.ini` names Adwaita Sans as the default interface font, so
`library/gtk3` and `library/gtk4` require this package. The font cache is
built by apps/fontconfig's trigger.

# system/plymouth

- Upstream: https://gitlab.freedesktop.org/plymouth/plymouth
- Releases: https://www.freedesktop.org/software/plymouth/releases/
- Source: freedesktop.org's release directory.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/plymouth

## Build

Meson with DRM, Pango, FreeType, udev and systemd integration; the GTK
(X11) renderer and the documentation are off. The default theme is `bgrt`
(the firmware logo with a spinner), as on Arch, and the text uses
Plymouth's default Cantarell (`apps/cantarell-fonts`). dracut's
`50plymouth` module (`system/dracut`) puts it in the initramfs with
plymouth's `plymouth-populate-initrd`. `-Dlogo` names a file nothing
ships yet, so the spinner theme draws no watermark.

`--sbindir=bin` puts `plymouthd` in `/usr/bin`, which matches Canopa's
merged `/usr` layout.

## Workarounds

`meson install` creates `/run/plymouth` and `/var/lib/plymouth`; the
script removes them. plymouthd creates its run directory itself, and
`plymouth.conf` (tmpfiles.d) creates `/var/lib/plymouth`, where it keeps
boot timing data.

## Tests

`meson test` runs what upstream defines (none in this release).

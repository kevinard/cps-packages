# library/libqrtr-glib

- Upstream: https://gitlab.freedesktop.org/mobile-broadband/libqrtr-glib
- Releases: https://gitlab.freedesktop.org/mobile-broadband/libqrtr-glib/-/tags
- Source: GitLab's archive of the `1.4.0` tag (upstream publishes no
  separate tarball).
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libqrtr-glib

## Build

Meson with GObject introspection; the gtk-doc API manual is off.

`library/libqmi` is built with `-Dqrtr=false`, so nothing uses this
library yet; QRTR modems (Qualcomm SoC and PCIe WWAN cards) need libqmi
and ModemManager rebuilt with QRTR on.

## Tests

`meson test`.

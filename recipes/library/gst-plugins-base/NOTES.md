# library/gst-plugins-base

- Upstream: https://gitlab.freedesktop.org/gstreamer/gstreamer (subproject
  `gst-plugins-base`)
- Releases: https://gstreamer.freedesktop.org/src/gst-plugins-base/
- Source: GStreamer's release server.
- Book: https://www.linuxfromscratch.org/blfs/view/systemd/multimedia/gst10-plugins-base.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/gstreamer
  (`gst-plugins-base-libs` and `gst-plugins-base`)

## Build

Features stay on `auto`, with the ones this tree wants enabled
explicitly so a missing dependency fails the configure step: ALSA, Ogg,
Vorbis, Opus, Theora, Pango, GL (EGL/GLX, Wayland, X11, GBM through
Mesa), X11/XVideo/XShm/XInput, DRM allocators, iso-codes and ORC.

Disabled: `cdparanoia` (on Arch's list, skipped by this effort),
`libvisual` and `tremor` (as Arch), the Qt 5 GL bits, docs and examples.

Arch splits the libraries and dependency-free plugins
(`gst-plugins-base-libs`) from the ALSA/Ogg/Opus/Pango/Theora/Vorbis
plugins. Here one package `library/gst-plugins-base` holds all
libraries and plugins; `apps/gst-plugins-base` holds the three tools.

## Tests

`meson test` runs with timeouts multiplied by 5. The tcp element tests
serve on loopback (`socket:inet`). The GL context, shader, memory and
pipeline tests listed in the recipe require a display or usable EGL
device. They are excluded from the headless sandbox run. The build
still ships the GL plugins for graphical sessions.

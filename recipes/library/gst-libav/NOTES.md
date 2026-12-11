# library/gst-libav

- Upstream: https://gitlab.freedesktop.org/gstreamer/gstreamer (subproject
  `gst-libav`)
- Releases: https://gstreamer.freedesktop.org/src/gst-libav/
- Source: GStreamer's release server.
- Book: https://www.linuxfromscratch.org/blfs/view/systemd/multimedia/gst10-libav.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/gstreamer
  (`gst-libav`)

## Build

Built against `library/ffmpeg` (media group). Documentation disabled.

## Tests

`meson test` runs with timeouts multiplied by 5.

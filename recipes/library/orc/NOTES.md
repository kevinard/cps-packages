# library/orc

- Upstream: https://gitlab.freedesktop.org/gstreamer/orc
- Releases: https://gstreamer.freedesktop.org/src/orc/
- Source: GStreamer's release server.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/orc

## Build

The recipe publishes `library/orc` (`liborc` and `liborc-test`, headers,
pkg-config files) and `devel/orc` (`orcc`, the compiler GStreamer
modules can use to regenerate their ORC code, and `orc-bugreport`).
Documentation (hotdoc), benchmarks and examples are disabled.

## Tests

`meson test` runs the whole suite.

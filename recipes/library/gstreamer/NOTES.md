# library/gstreamer

- Upstream: https://gitlab.freedesktop.org/gstreamer/gstreamer
- Releases: https://gstreamer.freedesktop.org/src/gstreamer/
- Source: GStreamer's release server. Arch builds the whole monorepo in
  one package base; this tree builds each module from its own release
  tarball (`library/gstreamer`, `library/gst-plugins-base`,
  `library/gst-plugins-good`, `library/gst-plugins-bad`,
  `library/gst-plugins-ugly`, `library/gst-libav`).
- Book: https://www.linuxfromscratch.org/blfs/view/systemd/multimedia/gstreamer10.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/gstreamer

## Build

`library/gstreamer` holds the libraries (including `libgstcheck`), core
elements and tracers, the plugin scanner under `/usr/libexec`, GIR and
typelibs, gdb helpers and translations. `apps/gstreamer` holds the
`gst-*-1.0` tools and their man pages.

Disabled:

- `ptp-helper`: the PTP clock helper is written in Rust and needs
  `CAP_NET_BIND_SERVICE`; PTP network clocks are not used on a desktop.
- `libdw`: backtraces use libunwind only. The tree's `library/libelf`
  ships libelf without elfutils' libdw.
- Documentation (hotdoc), examples, benchmarks.

`package-name` and `package-origin` name this tree, as Arch names itself.

## Tests

`meson test` runs the whole suite with timeouts multiplied by 5, as Arch
does. `XDG_RUNTIME_DIR` points at a private directory. The network clock
tests use loopback UDP, so the recipe allows `socket:inet`.

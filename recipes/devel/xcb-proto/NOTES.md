# devel/xcb-proto

- Upstream: https://xcb.freedesktop.org/ (repository: https://gitlab.freedesktop.org/xorg/proto/xcbproto)
- Releases: https://xorg.freedesktop.org/archive/individual/proto/
- Source: x.org's release archive on xorg.freedesktop.org, because
  www.x.org/pub redirects to plain HTTP, which CPS refuses
  (`docs/blfs-migration.md`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/xcb-proto.html#xcb-proto

## Build

Configured with `$XORG_CONFIG` from `devel/xorg-build-config` and
`PYTHON=python3`. The package ships the Python code generator (`xcbgen`)
that libxcb uses, so it requires Python at run time. The removal of
`lib/pkgconfig/xcb-proto.pc` comes from the book.

## Tests

`make check` runs the upstream suite.

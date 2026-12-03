# devel/xorgproto

- Upstream: https://gitlab.freedesktop.org/xorg/proto/xorgproto
- Releases: https://xorg.freedesktop.org/archive/individual/proto/
- Source: x.org's release archive on xorg.freedesktop.org, because
  www.x.org/pub redirects to plain HTTP, which CPS refuses
  (`docs/blfs-migration.md`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/xorgproto.html#xorgproto

## Build

Meson uses `$XORG_PREFIX` from `devel/xorg-build-config`. As the book
does, the documentation directory gets the version suffix.

## Tests

`meson test` runs the upstream suite.

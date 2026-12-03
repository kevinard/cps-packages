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

## License

The `COPYING-*` files were matched notice by notice against the SPDX
templates. SGI's notice in `COPYING-kbproto` and `COPYING-xextproto`
and XFree86's in `COPYING-fontsproto` and `COPYING-x11proto` are close
variants, counted as HPND and MIT-open-group.

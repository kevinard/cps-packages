# library/libxmu

- Upstream: https://gitlab.freedesktop.org/xorg/lib/libxmu
- Releases: https://xorg.freedesktop.org/archive/individual/lib/
- Source: X.Org's release archive on `xorg.freedesktop.org`.
  `https://www.x.org/pub/` redirects to plain HTTP, which CPS refuses
  (docs/blfs-migration.md).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7lib.html#xorg7-lib

## Build

The toolchain requests GLib (`library/glib`, `apps/glib`), a build
requirement canopa-linux recorded; upstream's unit tests are built with
it.

## Tests

`make check` runs upstream's tests.

## License

`COPYING` has The Open Group's notice (`MIT-open-group`), Digital's
(`HPND`), XFree86's (`X11`) and `ISC` (`reallocarray`).

# apps/xinit

- Upstream: https://gitlab.freedesktop.org/xorg/app/xinit
- Releases: https://xorg.freedesktop.org/archive/individual/app/
- Source: x.org's release archive on xorg.freedesktop.org, because
  www.x.org/pub redirects to plain HTTP, which CPS refuses
  (`docs/blfs-migration.md`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/xinit.html

## Build

Configured with `$XORG_CONFIG` from `/etc/profile.d/xorg.sh`, which
`devel/xorg-build-config` provides.

`--with-xinitdir=/etc/X11/app-defaults` follows the book.

## Tests

None: the package has no test suite.

## License

`COPYING`: MIT-open-group (The Open Group) and X11 (Apple).

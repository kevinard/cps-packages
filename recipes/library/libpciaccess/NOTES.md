# library/libpciaccess

- Upstream: https://gitlab.freedesktop.org/xorg/lib/libpciaccess
- Releases: https://xorg.freedesktop.org/archive/individual/lib/
- Source: X.Org's archive on xorg.freedesktop.org. `www.x.org/pub`
  redirects to plain HTTP, which CPS refuses (docs/blfs-migration.md).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7lib.html

## Build

The script sources `/etc/profile.d/xorg.sh` from
`devel/xorg-build-config` for `XORG_PREFIX`.

## Tests

`ninja test` runs, but the release declares no tests.

## License

`COPYING` has MIT notices (IBM and others, Zanoni and Vignatti), an
ISC notice (Kettenis and others) and the XFree86 notice (`X11`).

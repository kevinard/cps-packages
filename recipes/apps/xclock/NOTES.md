# apps/xclock

- Upstream: https://gitlab.freedesktop.org/xorg/app/xclock
- Releases: https://xorg.freedesktop.org/archive/individual/app/
- Source: x.org's release archive on xorg.freedesktop.org, because
  www.x.org/pub redirects to plain HTTP, which CPS refuses
  (`docs/blfs-migration.md`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/xclock.html

## Build

Configured with `$XORG_CONFIG` from `/etc/profile.d/xorg.sh`, which
`devel/xorg-build-config` provides.

## Tests

None: the package has no test suite.

## License

`COPYING`: MIT-open-group (The Open Group), HPND (Digital) and MIT
(Oracle).

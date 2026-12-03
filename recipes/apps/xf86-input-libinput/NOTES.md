# apps/xf86-input-libinput

- Upstream: https://gitlab.freedesktop.org/xorg/driver/xf86-input-libinput
- Releases: https://xorg.freedesktop.org/archive/individual/driver/
- Source: x.org's release archive on xorg.freedesktop.org, because
  www.x.org/pub redirects to plain HTTP, which CPS refuses
  (`docs/blfs-migration.md`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7driver.html#xorg-libinput-driver

## Build

Configured with `$XORG_CONFIG` from `/etc/profile.d/xorg.sh`, which
`devel/xorg-build-config` provides.

## Tests

`make check` runs the upstream tests.

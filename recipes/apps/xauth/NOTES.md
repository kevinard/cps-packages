# apps/xauth

- Upstream: https://gitlab.freedesktop.org/xorg/app/xauth
- Releases: https://xorg.freedesktop.org/archive/individual/app/
- Source: x.org's release archive on xorg.freedesktop.org, because
  www.x.org/pub redirects to plain HTTP, which CPS refuses
  (`docs/blfs-migration.md`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7app.html

## Build

Configured with `$XORG_CONFIG` from `/etc/profile.d/xorg.sh`, which
`devel/xorg-build-config` provides.

## Tests

`make -k check` runs the upstream tests with `DATADIR` set to a
directory in the build tree; the reason for `DATADIR` is not recorded.
canopa-linux also gave that directory to its `builder` user with
`chown`, which CPS does not need, since builds already run as
`builder`.

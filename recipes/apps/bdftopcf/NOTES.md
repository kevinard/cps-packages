# apps/bdftopcf

- Upstream: https://gitlab.freedesktop.org/xorg/util/bdftopcf
- Releases: https://xorg.freedesktop.org/archive/individual/util/
- Source: x.org's release archive on xorg.freedesktop.org, because
  www.x.org/pub redirects to plain HTTP, which CPS refuses
  (`docs/blfs-migration.md`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7legacy.html

## Build

Configured with `$XORG_CONFIG` from `/etc/profile.d/xorg.sh`, which
`devel/xorg-build-config` provides.

## Tests

None: the Automake build declares no tests.

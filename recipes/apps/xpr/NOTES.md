# apps/xpr

- Upstream: https://gitlab.freedesktop.org/xorg/app/xpr
- Releases: https://xorg.freedesktop.org/archive/individual/app/
- Source: x.org's release archive on xorg.freedesktop.org, because
  www.x.org/pub redirects to plain HTTP, which CPS refuses
  (`docs/blfs-migration.md`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7app.html

## Build

Configured with `$XORG_CONFIG` from `/etc/profile.d/xorg.sh`, which
`devel/xorg-build-config` provides.

## Tests

None: the Automake build declares no tests.

## License

`COPYING`: Oracle's MIT notice, the X Consortium's (X11), and the
University of Wisconsin and Hewlett-Packard notices (HPND).

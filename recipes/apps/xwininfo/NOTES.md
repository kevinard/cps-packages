# apps/xwininfo

- Upstream: https://gitlab.freedesktop.org/xorg/app/xwininfo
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

`COPYING`: Oracle's MIT notice, The Open Group's, and Kim Woelders'
(HPND-sell-variant). The Open Group's notice here pairs the
MIT-open-group grant with ICU's warranty disclaimer; no SPDX identifier
matches it exactly, and it is counted as MIT-open-group.

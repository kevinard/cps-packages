# apps/font-bh-type1

- Upstream: https://gitlab.freedesktop.org/xorg/font/bh-type1
- Releases: https://xorg.freedesktop.org/archive/individual/font/
- Source: x.org's release archive on xorg.freedesktop.org, because
  www.x.org/pub redirects to plain HTTP, which CPS refuses
  (`docs/blfs-migration.md`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7font.html

## Build

Configured with `$XORG_CONFIG` from `/etc/profile.d/xorg.sh`, which
`devel/xorg-build-config` provides.

The script deletes the `fonts.dir`, `fonts.scale` and `encodings.dir`
files the install made: the `xorg-font-indexes` trigger of
`apps/mkfontscale` generates them on the installed system.

## Tests

None: the Automake build declares no tests.

## License

The Luxi fonts license forbids modification and has no SPDX identifier,
so the package uses `LicenseRef-Luxi`; the script installs `COPYING`.
Fedora does not ship these fonts because of that license.

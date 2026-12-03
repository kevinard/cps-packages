# apps/font-misc-ethiopic

- Upstream: https://gitlab.freedesktop.org/xorg/font/misc-ethiopic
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

This package also ships the book's `/usr/share/fonts/X11-OTF` and
`/usr/share/fonts/X11-TTF` links to the X11 font directories.

## Tests

None: the Automake build declares no tests.

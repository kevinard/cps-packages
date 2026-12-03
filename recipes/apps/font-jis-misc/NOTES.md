# apps/font-jis-misc

- Upstream: https://gitlab.freedesktop.org/xorg/font/jis-misc
- Releases: https://xorg.freedesktop.org/archive/individual/font/
- Source: x.org's release archive on xorg.freedesktop.org, because
  www.x.org/pub redirects to plain HTTP, which CPS refuses
  (`docs/blfs-migration.md`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7legacy.html

## Build

Configured with `$XORG_CONFIG` from `/etc/profile.d/xorg.sh`, which
`devel/xorg-build-config` provides.

The script deletes the `fonts.dir`, `fonts.scale` and `encodings.dir`
files the install made: the `xorg-font-indexes` trigger of
`apps/mkfontscale` generates them on the installed system.

The toolchain requests `apps/bdftopcf`, which compiles the BDF
sources to PCF.

## Tests

None: the Automake build declares no tests.

## License

The fonts carry only "from JIS X 9051-1984 (and 9052-1983), by
permission to use", with no further terms. The package uses
`LicenseRef-JIS-Permission`; the script installs `COPYING`. Fedora
treats the glyphs as not copyrightable.

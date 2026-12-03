# devel/xtrans

- Upstream: https://gitlab.freedesktop.org/xorg/lib/libxtrans
- Releases: https://xorg.freedesktop.org/archive/individual/lib/
- Source: x.org's release archive on xorg.freedesktop.org, because
  www.x.org/pub redirects to plain HTTP, which CPS refuses
  (`docs/blfs-migration.md`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7lib.html#xorg7-lib

## Build

Configured with `$XORG_CONFIG` from `devel/xorg-build-config`. xtrans is
source code that X libraries compile in, so the package has no binaries.

## Tests

`make check` runs, but this release declares no tests, so it only checks
that the target completes.

## License

`COPYING`: HPND, HPND-sell-variant, MIT, MIT-open-group and X11
notices.

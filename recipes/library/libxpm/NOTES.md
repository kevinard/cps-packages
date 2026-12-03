# library/libxpm

- Upstream: https://gitlab.freedesktop.org/xorg/lib/libxpm
- Releases: https://xorg.freedesktop.org/archive/individual/lib/
- Source: X.Org's release archive on `xorg.freedesktop.org`.
  `https://www.x.org/pub/` redirects to plain HTTP, which CPS refuses
  (docs/blfs-migration.md).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7lib.html#xorg7-lib

## Build

- `--disable-open-zfile`, as the book configures libXpm: libXpm does not
  open compressed `.xpm.Z` and `.xpm.gz` files through external
  decompressors.
- The toolchain requests GLib (`library/glib`, `apps/glib`), a build
  requirement canopa-linux recorded; upstream's unit tests are built
  with it.
- Two packages: `library/libxpm` (library, headers, section 3 manual
  pages) and `apps/libxpm-tools` (`cxpm`, `sxpm` and their manual pages).

## Tests

`make check` runs upstream's tests.

## License

`COPYING` has the Groupe Bull, Arnaud Le Hors and Lorens Younes
notices (`X11`) and Oracle's MIT notice. Both packages use the same
expression.

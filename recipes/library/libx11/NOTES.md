# library/libx11

- Upstream: https://gitlab.freedesktop.org/xorg/lib/libx11
- Releases: https://xorg.freedesktop.org/archive/individual/lib/
- Source: X.Org's archive on xorg.freedesktop.org. `www.x.org/pub`
  redirects to plain HTTP, which CPS refuses (docs/blfs-migration.md).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7lib.html

Version 1.8.14 comes from the BLFS development book (see
docs/blfs-migration.md); canopa-linux built 1.8.13.

## Build

The script sources `/etc/profile.d/xorg.sh` from
`devel/xorg-build-config` for the book's `XORG_CONFIG` options.

## Tests

`make check` runs.

## License

`COPYING` lists dozens of notices. By SPDX identifier: MIT (Oracle,
Josh Triplett), `MIT-open-group`, `X11` (X Consortium, XFree86, FSF),
`HPND` and `HPND-sell-variant` (Digital, Fujitsu, Sony, OMRON, SGI and
others), `HPND-doc` and `HPND-doc-sell` (the specifications installed in
`usr/share/doc`), `TekHVC` (the Xcms TekHVC code), `BSD-1-Clause`
(uthash) and `ISC` (`reallocarray`).

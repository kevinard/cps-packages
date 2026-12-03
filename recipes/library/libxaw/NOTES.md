# library/libxaw

- Upstream: https://gitlab.freedesktop.org/xorg/lib/libxaw
- Releases: https://xorg.freedesktop.org/archive/individual/lib/
- Source: X.Org's archive on xorg.freedesktop.org. `www.x.org/pub`
  redirects to plain HTTP, which CPS refuses (docs/blfs-migration.md).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7lib.html

## Build

The script sources `/etc/profile.d/xorg.sh` from
`devel/xorg-build-config` for the book's `XORG_CONFIG` options.

## Tests

`make check` runs, but has no automated tests. The interactive Xaw
examples, which upstream leaves disabled, need an X server.

## License

`COPYING` has The Open Group's notice (`MIT-open-group`), XFree86 and
X Consortium notices (`X11`), OMRON's (`HPND-sell-variant`), Digital's
and Prentice Hall's (`HPND`), and Digital's documentation notice
(`HPND-doc`) for the installed specification.

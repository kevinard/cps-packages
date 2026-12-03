# library/libfontenc

- Upstream: https://gitlab.freedesktop.org/xorg/lib/libfontenc
- Releases: https://xorg.freedesktop.org/archive/individual/lib/
- Source: X.Org's archive on xorg.freedesktop.org. `www.x.org/pub`
  redirects to plain HTTP, which CPS refuses (docs/blfs-migration.md).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7lib.html

Version 1.1.10 comes from the BLFS development book (see
docs/blfs-migration.md); canopa-linux built 1.1.9.

## Build

The script sources `/etc/profile.d/xorg.sh` from
`devel/xorg-build-config` for the book's `XORG_CONFIG` options.

## Tests

`make check` runs, but the Autotools build declares no tests. The Meson
build has a pytest suite in `test/` that is not run yet.

## License

`COPYING`: Juliusz Chroboczek's MIT notice.

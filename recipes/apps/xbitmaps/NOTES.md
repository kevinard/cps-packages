# apps/xbitmaps

- Upstream: https://gitlab.freedesktop.org/xorg/data/bitmaps
- Releases: https://xorg.freedesktop.org/archive/individual/data/
- Source: x.org's release archive on xorg.freedesktop.org, because
  www.x.org/pub redirects to plain HTTP, which CPS refuses
  (`docs/blfs-migration.md`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/xbitmaps.html

## Tests

`make check` runs, but the Automake build declares no tests.

## License

`COPYING`: ICU (The Open Group's "copyright notice(s)" grant) and HPND
(Evans & Sutherland).

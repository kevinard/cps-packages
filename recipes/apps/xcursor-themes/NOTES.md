# apps/xcursor-themes

- Upstream: https://gitlab.freedesktop.org/xorg/data/cursors
- Releases: https://xorg.freedesktop.org/archive/individual/data/
- Source: x.org's release archive on xorg.freedesktop.org, because
  www.x.org/pub redirects to plain HTTP, which CPS refuses
  (`docs/blfs-migration.md`).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/xcursor-themes.html

## Build

Configured with `--prefix=/usr`, not `$XORG_CONFIG`. The toolchain
requests `apps/xcursorgen`, which builds the cursors.

## Tests

None: the Automake build declares no tests.

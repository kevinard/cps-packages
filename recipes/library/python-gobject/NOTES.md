# library/python-gobject

- Upstream: https://gitlab.gnome.org/GNOME/pygobject
- Releases: https://download.gnome.org/sources/pygobject/
- Source: GNOME's release server. Two Meson subprojects come as upstream
  archives of the commits canopa-linux used as git checkouts
  (docs/blfs-migration.md, "Test inputs"):
  - `pythoncapi-compat`: GitHub's archive of
    https://github.com/python/pythoncapi-compat at `22811c3f`.
  - `gobject-introspection-tests`: GNOME GitLab's archive of
    https://gitlab.gnome.org/GNOME/gobject-introspection-tests at
    `53e6bc97`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-modules.html#pygobject3

## Build

Built with Meson (`--wrap-mode=nofallback`), with the two subprojects
unpacked into `subprojects/`.

## Tests

`ninja test` runs inside `dbus-run-session`, so the toolchain requests
`system/dbus`. As the book does, `tests/test_gdbus.py` and
`tests/test_overrides_gtk.py` are moved aside first.

canopa-linux ran the suite through a VM-only GUI wrapper with a private
Python prefix and pytest observer; those are gone. The import also
requested `apps/xorg-server` and `apps/xauth` for that wrapper's display.
Nothing in the suite starts an X server and the GTK override tests are
moved aside, so the recipe no longer requests them.

## Workarounds

The asyncio event loop tests serve on loopback sockets, so the recipe
allows `socket:inet` and `socket:inet6`. Without it, 29 tests fail.

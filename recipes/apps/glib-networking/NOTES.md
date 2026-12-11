# apps/glib-networking

- Upstream: https://gitlab.gnome.org/GNOME/glib-networking
- Releases: https://download.gnome.org/sources/glib-networking/
- Source: GNOME's release server.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/basicnet/glib-networking.html

## Build

Built with GnuTLS and `-Dlibproxy=disabled`, as canopa-linux recorded.
The package requires `apps/gsettings-desktop-schemas`, as Arch does: the
GNOME proxy module reads `org.gnome.system.proxy`, and GIO clients
abort when that schema is missing.
Its VM build helper is replaced by plain Meson commands.

## Tests

`ninja test` runs the upstream suite.

## Workarounds

- The TLS connection tests serve on loopback, so the recipe allows
  `socket:inet` and `socket:inet6`.
- Build toolchains do not run GLib's schema trigger, so the GNOME proxy
  test finds no compiled GSettings schemas. The script compiles the
  installed schemas (from `apps/gsettings-desktop-schemas`) into a
  private directory with `glib-compile-schemas --targetdir` and passes
  it as `GSETTINGS_SCHEMA_DIR`.

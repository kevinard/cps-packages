# library/at-spi2-core

- Upstream: https://gitlab.gnome.org/GNOME/at-spi2-core
- Releases: https://download.gnome.org/sources/at-spi2-core/
- Source: GNOME's release server.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/at-spi2-core.html#at-spi2-core

## Build

Built without the GTK 2 ATK adaptor, as the book does. The install's
`gschemas.compiled` is deleted: GLib's schema trigger owns that cache on
the installed system.

The toolchain requests `apps/xorg-server` and `apps/xauth`; the reason is
not recorded.

## Tests

All ten upstream suites run under `dbus-run-session`. They use the
accessibility bus, which the session bus starts from
`org.a11y.Bus.service`, and the bus launcher reads its configuration from
the prefix it was built for. So the script builds a second copy with the
prefix `/build/at-spi2-test`, installs it there (with `env -u DESTDIR`),
and runs the tests from that build under a session bus configuration that
adds the private service directory. `LD_LIBRARY_PATH` points at the
private libraries because activated services inherit the bus environment
and the installed copies have no build RPATH.

## Workarounds

The suite reads the installed GSettings schemas, and build toolchains do
not run GLib's schema trigger. The script compiles them into a private
`GSETTINGS_SCHEMA_DIR` with `glib-compile-schemas --targetdir`.

canopa-linux copied the package into the root and ran its tests through
helpers that existed only in its VM; both are gone.

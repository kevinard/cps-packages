# library/dbus-glib

- Upstream: https://gitlab.freedesktop.org/dbus/dbus-glib
- Releases: https://dbus.freedesktop.org/releases/dbus-glib/
- Source: the D-Bus project's release server.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/dbus-glib

Deprecated upstream in favour of GDBus; still linked by older programs
(libdbusmenu's tests, some GTK 3 applications).

## Build

Arch's configuration with `--enable-tests`, so `make check` has its test
programs. The recipe publishes `library/dbus-glib` and `apps/dbus-glib`
(`dbus-binding-tool` and its man page). Bash completion stays off, the
upstream default (it would install into `/etc/bash_completion.d`).

gtk-doc is not in the toolchain, so `configure` leaves the documentation
build off; `make install` still installs the HTML reference that the
release tarball ships prebuilt, which `library/dbus-glib` collects in its
`doc` facet.

## Tests

`make check` runs the suite, which starts private `dbus-daemon`s, so the
toolchain requests `system/dbus`.

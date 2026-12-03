# apps/gsettings-desktop-schemas

- Upstream: https://gitlab.gnome.org/GNOME/gsettings-desktop-schemas
- Releases: https://download.gnome.org/sources/gsettings-desktop-schemas/
- Source: GNOME's release server.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/gnome/gsettings-desktop-schemas.html

## Build

The `sed` on `schemas/*.in` is the book's: it moves the `/system`
schema paths under `/org/gnome`. Built with `-Dintrospection=true`.

canopa-linux compiled the system schema cache after installing; here
the `schemas` trigger of `apps/glib` does that on the installed system.
The script only validates the staged schemas with
`glib-compile-schemas --strict --dry-run`.

## Tests

None: the package has no test suite.

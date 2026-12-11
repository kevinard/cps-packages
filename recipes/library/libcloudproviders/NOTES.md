# library/libcloudproviders

- Upstream: https://gitlab.gnome.org/World/libcloudproviders
- Releases: https://download.gnome.org/sources/libcloudproviders/
- Source: GNOME's release server.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libcloudproviders

## Build

Upstream defaults: introspection and Vala bindings on. The API reference
(`-Ddocumentation`, gi-docgen) is off. GTK 3 and GTK 4 link it for the
file chooser's cloud provider entries.

## Tests

`meson test` runs, but upstream defines no tests: `test/` holds example
programs that are built only with `-Dinstalled-tests=true`.

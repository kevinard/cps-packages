# system/mobile-broadband-provider-info

- Upstream: https://gitlab.gnome.org/GNOME/mobile-broadband-provider-info
- Releases: https://download.gnome.org/sources/mobile-broadband-provider-info/
- Source: GNOME's release server.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/mobile-broadband-provider-info

## Build

Meson; xsltproc generates the APN variant of the database.

## Tests

`meson test` validates the XML against its schema with xmllint.

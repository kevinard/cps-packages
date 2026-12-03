# apps/cantarell-fonts

- Upstream: https://gitlab.gnome.org/GNOME/cantarell-fonts
- Releases: https://download.gnome.org/sources/cantarell-fonts/
- Source: GNOME's release server.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/TTF-and-OTF-fonts.html

## Build

Nothing is compiled: the script copies the release's prebuilt `.otf`
files into `/usr/share/fonts/cantarell`, as the BLFS TTF and OTF fonts
page describes.

`system/font-cache-config` is a run-time dependency that the BLFS import
dropped to break a cycle; images that need it install it explicitly
(`docs/blfs-migration.md`).

## Tests

None: the package has no test suite.

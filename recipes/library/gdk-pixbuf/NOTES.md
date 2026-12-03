# library/gdk-pixbuf

- Upstream: https://gitlab.gnome.org/GNOME/gdk-pixbuf
- Releases: https://download.gnome.org/sources/gdk-pixbuf/
- Source: GNOME's release server.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/gdk-pixbuf.html#gdk-pixbuf

## Build

The built-in PNG, GIF, JPEG and TIFF loaders and the thumbnailer are
disabled; the reason is not recorded. Glycin support is enabled only when
`pkgconf glycin-2` succeeds, and the toolchain does not request glycin.

The recipe publishes `library/gdk-pixbuf` (the library, empty loader
directory, GIR data, installed tests and translations) and
`apps/gdk-pixbuf` (the tools). The manifests hard-code the loader binary
version `2.10.0`; the script checks that the `.pc` file's binary version
has the expected form.

`apps/gdk-pixbuf`'s `pixbuf-loaders` trigger runs
`gdk-pixbuf-query-loaders --update-cache` on the installed system to
write `loaders.cache`. canopa-linux ran it on the build root, which is
read-only here.

## Tests

`ninja test` runs the upstream suite. The toolchain requests
`system/shared-mime-info`, which the tests need to detect image types.

## Workarounds

Build toolchains do not run triggers, so no loader cache exists at build
time.

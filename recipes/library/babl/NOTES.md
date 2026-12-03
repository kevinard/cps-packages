# library/babl

- Upstream: https://gegl.org/babl/ (repository: https://gitlab.gnome.org/GNOME/babl)
- Releases: https://download.gimp.org/pub/babl/
- Source: GIMP's download server, where babl releases are published.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/babl.html#babl

## Build

The recipe publishes `library/babl` (the library, extensions, headers,
GIR data and HTML documentation) and `apps/babl` (the command-line
tool). As the book does, the HTML documentation is copied into
`/usr/share/gtk-doc/html/babl`.

## Tests

`ninja test` runs the upstream suite.

## License

LGPL-3.0-or-later, except the gggl extensions and `gegl-fixups.c`,
which are GPL-3.0-or-later and ship in `library/babl`.

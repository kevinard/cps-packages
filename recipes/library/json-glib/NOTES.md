# library/json-glib

- Upstream: https://gitlab.gnome.org/GNOME/json-glib
- Releases: https://download.gnome.org/sources/json-glib/
- Source: GNOME's release server.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/json-glib.html

## Build

The recipe publishes `library/json-glib` (the library, headers, GIR and
typelib, installed tests, translations) and `apps/json-glib` (the
`json-glib-*` tools and their man pages). Introspection and the man pages
are enabled as the book does; `library/python-docutils` is requested for
the man pages.

## Tests

`ninja test` runs.

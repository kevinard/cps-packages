# library/libnotify

- Upstream: https://gitlab.gnome.org/GNOME/libnotify
- Releases: https://download.gnome.org/sources/libnotify/
- Source: GNOME's release server.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libnotify

## Build

The recipe publishes `library/libnotify` and `apps/libnotify-tools`
(`notify-send` and its man page, built with xsltproc). The gi-docgen
reference and the xmlto DocBook spec are off.

The man page is DocBook 5, and `meson.build` asks for the namespaced
stylesheets (`docbook-xsl-ns`). The tree's `devel/docbook-xsl` is the
non-namespaced build, which strips the DocBook 5 namespace before
transforming, so the script points the stylesheet URI at it.

## Tests

`meson test` runs upstream's default setup: each test talks to a
python-dbusmock notification daemon in `dbus-run-session`. The test
programs link GTK 4. The `graphical` suite (`image`, `persistence`) needs
`xvfb-run`, which the tree lacks, so upstream's setup leaves it out; the
`interactive` suite never runs unattended.

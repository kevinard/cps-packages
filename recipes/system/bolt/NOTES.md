# system/bolt

- Upstream: https://gitlab.freedesktop.org/bolt/bolt
- Releases: https://gitlab.freedesktop.org/bolt/bolt/-/tags
- Source: GitLab tag archive (the same file Arch uses).
- Book: https://www.linuxfromscratch.org/blfs/view/systemd/general/bolt.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/bolt

## Build

Meson defaults (privileged group `wheel`), man pages with asciidoc's a2x.
boltd's database `/var/lib/boltd` comes from `StateDirectory=` in
`bolt.service`, so nothing is installed under `/var`.

a2x validates the generated DocBook with `xmllint` and renders it with
`xsltproc` and the DocBook stylesheets, hence `devel/libxml2-tools`,
`devel/libxslt-tools`, `devel/docbook-xml` and `devel/docbook-xsl`.
Toolchains do not run docbook-xml's catalog trigger, so the script points
`XML_CATALOG_FILES` at the catalog fragments.

## Tests

`meson test`: unit tests under umockdev, and the Python integration tests
against python-dbusmock.

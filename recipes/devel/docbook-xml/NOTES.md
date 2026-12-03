# devel/docbook-xml

- Upstream: https://docbook.org/
- Releases: https://archive.docbook.org/xml/
- Source: the DocBook project's archive.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/pst/docbook.html#DocBook

## Build

The archive is a `.zip`. The tree has no `unzip`, so the script unpacks
it with `bsdunzip` from `apps/libarchive-tools`.

As the book does, the DTDs go to `/usr/share/xml/docbook/xml-dtd-4.5`,
and their `catalog.xml` also maps the 4.1.2 to 4.4 identifiers onto 4.5.
Instead of editing `/etc/xml/catalog` in place, the recipe installs a
fragment, `/usr/share/xml/catalog.d/docbook-xml-4.5.xml`, and an
`/etc/xml/catalog` that only chains to `/usr/share/xml/catalog`. The
manifest's `xml-catalog` trigger runs `/usr/libexec/canopa/xml-catalog`,
which rebuilds `/usr/share/xml/catalog` from every fragment in
`catalog.d`, so other DocBook packages register the same way.

canopa-linux ran that script during the build; here it runs only as an
install trigger.

## Tests

None: the archive is DTDs and data with no test suite.

## Workarounds

Build toolchains do not run triggers, so `/usr/share/xml/catalog` does not
exist at build time. Recipes that need the DocBook DTDs offline set
`XML_CATALOG_FILES` to the fragment files themselves.

## License

The DTD and modules carry the DocBook DTD notice (DocBook-DTD); the
ISO entity sets in `ent/` carry ISO 8879's notice (ISO-permission).

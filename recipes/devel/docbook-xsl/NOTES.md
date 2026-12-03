# devel/docbook-xsl

- Upstream: https://github.com/docbook/xslt10-stylesheets
- Releases: https://github.com/docbook/xslt10-stylesheets/releases
- Sources: the project's GitHub release assets, the `nons`
  (non-namespaced) stylesheets and the documentation tarball.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/pst/docbook-xsl.html#docbook-xsl

## Patches

- `0001-docbook-xsl-nons-1-79-2-stack-fix-1.patch`: BLFS's patch, from
  Debian (bug 750593). `string.subst` in `lib/lib.xsl` is recursive and
  overflows the stack on long strings with many matches; the patch uses
  the EXSLT `replace` function when the processor has it. Upstream status
  "Unsure" in its header.

## Build

The stylesheets go to `/usr/share/xml/docbook/xsl-stylesheets-nons-1.79.2`
as the book does. They register through a catalog fragment in
`/usr/share/xml/catalog.d`, which `devel/docbook-xml`'s `xml-catalog`
trigger merges into `/usr/share/xml/catalog`, instead of editing
`/etc/xml/catalog`. The fragment rewrites the cdn.docbook.org and
docbook.sourceforge.net URIs to the local copy.

## Tests

None: the book says the distribution has no meaningful suite with these
dependencies.

## Workarounds

Build toolchains do not run triggers, so the merged catalog is missing at
build time. Recipes that use the stylesheets (`apps/xdg-user-dirs`,
`library/polkit`, `system/shared-mime-info`, `library/libjxl`) set
`XML_CATALOG_FILES` to the fragment files.

## License

The stylesheets' `COPYING` is SPDX's `DocBook-XML` text (the SPDX name
is misleading). The documentation is MIT. The script also installs
the bundled third-party code the book copies: `extensions/` (webhelp
indexer BSD-3-Clause, Lucene, TagSoup and Xalan Apache-2.0, Saxon 6.5
MPL-1.0), `webhelp/` (jQuery, MIT OR GPL-2.0-only), and `tools/lib`
(Saxon 9 HE MPL-1.0, Jython PSF-2.0, XML Calabash GPL-2.0-only OR
CDDL-1.0, Apache Commons, Xerces and xmlresolver Apache-2.0, xml-apis
with W3C's DOM license, Jing and isorelax BSD-3-Clause and MIT,
ant-contrib Apache-1.1).

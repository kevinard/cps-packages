# library/libjxl

- Upstream: https://github.com/libjxl/libjxl
- Releases: https://github.com/libjxl/libjxl/tags
- Source: GitHub's archive of the `v0.13.0` tag. Two test inputs are
  GitHub archives of pinned commits, the ones libjxl's `deps.sh` fetches
  for its tests: googletest `6910c9d`
  (https://github.com/google/googletest) and libjxl's test data `73695d3`
  (https://github.com/libjxl/testdata).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libjxl.html

Version 0.13.0 comes from the BLFS development book; canopa-linux built
0.12.0. It changes the library's soname, so its users rebuild against it
(docs/blfs-migration.md).

## Build

The CMake options are the book's: shared libraries, the system lcms2
instead of skcms, no sjpeg, no GIMP or GDK-Pixbuf plugins. The script
builds the payload in `build/` with tests off, then configures a second
tree, `build-tests/`, with `BUILD_TESTING=ON` to run the suite; only
`build/` is installed.

The man pages of the tools are built by `a2x` only when asciidoc is
present, so the toolchain requests `devel/asciidoc`, plus
`devel/libxml2-tools`, `devel/libxslt-tools`, `devel/docbook-xml` and
`devel/docbook-xsl`, which `a2x` runs. `devel/asciidoc` does not require
them itself; the fix was kept local to libjxl.

The APNG reader in `lib/extras` comes from apngdis (zlib license); it
ends up in the tools and in `libjxl_extras_codec.a`, hence
`BSD-3-Clause AND Zlib`.

The recipe publishes `library/libjxl` (the libraries and headers, static
archives in the `devel` facet) and `apps/libjxl-tools` (`cjxl`, `djxl`,
the other tools and their man pages).

## Tests

`ninja test` runs the whole suite in `build-tests/`. canopa-linux ran it
with NumPy from a private Python environment; the tree has no NumPy, and
the suite passes without it.

## Workarounds

Build toolchains do not run `devel/docbook-xml`'s catalog trigger, so the
script points `XML_CATALOG_FILES` at the DocBook catalog fragments for
`a2x`.

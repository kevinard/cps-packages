# library/graphviz

- Upstream: https://graphviz.org/ (repository: https://gitlab.com/graphviz/graphviz)
- Releases: https://gitlab.com/graphviz/graphviz/-/releases
- Source: GitLab's archive of the `16.1.2` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/graphviz.html#graphviz

Graphviz 16 renamed `libcgraph.so.10` and `libxdot.so.5`, so their users
need a rebuild (`docs/blfs-migration.md`).

## Patches

- `0001-tests-link-gd-plugin-only-when-built.patch`: the C++ tests link
  `gvplugin_gd` unconditionally, but the target exists only when CMake
  finds libgd, which the tree does not package. The patch links it
  under `GD_FOUND`, as `cmd/dot` does. Not upstream.

## Build

The two `sed`s are the book's: they drop the `$ORIGIN` RPATH from
`lib/CMakeLists.txt` and clear `GZIP` in `CMakeCache.txt`.

The toolchain requests `library/libltdl`. Without it, CMake builds with
`ENABLE_LTDL=OFF`, `dot` knows only its built-in formats, and the plugin
trigger registers nothing; revision 16.1.2-3 fixed that. It also requests
`devel/bison` and `devel/flex`: CMake defines `BISON_TARGET` only when it
finds bison.

The recipe publishes `library/graphviz` (the core libraries, headers,
`.pc` and CMake files, and data) and `apps/graphviz` (the tools, the
plugins and Tcl bindings in `/usr/lib/graphviz`, and the
`graphviz-plugins` trigger). The plugins live outside the standard
library directories, so CPS generates no soname capabilities for them;
`gvpack`, `dot_builtins` and the Tcl bindings link them, so they ship in
the same package (revision 16.1.2-2).

The install runs `dot -c` and writes `/usr/lib/graphviz/config8`. The
script deletes it: the `graphviz-plugins` trigger generates it on the
installed system.

## Tests

Both upstream suites run:

- The C++ tests (`with_cxx_tests=ON`, Catch2 with RapidXML NS and
  SVG++ to parse the SVG output) run under `ctest` after the build,
  with the build tree's plugins registered in `plugin/dot_layout`
  through `GVBINDIR`, as upstream's CI does. The toolchain requests
  `devel/catch2`, `devel/rapidxml-ns`, `devel/svgpp` and
  `library/boost` for them. They link the C++ API, so the build
  enables it (`with_cxx_api=ON`, as upstream's CI does) and
  `library/graphviz` ships `libcgraph++` and `libgvc++` with their
  headers since revision 16.1.2-5.
- The pytest suite in `tests/` runs after the install, against
  `$DESTDIR`: `PATH`, `LD_LIBRARY_PATH` and `TCLLIBPATH` point there,
  `GVBINDIR` at a private directory where `dot -c` registers the
  installed plugins, and `CFLAGS`/`LDFLAGS` let the tests that compile
  C programs find the headers and libraries (`build_system=cmake`
  tells them not to use pkg-config). It needs `library/python-pexpect`
  and `library/python-pillow`. Tests for tools this build does not
  have (gvedit, smyrna, mingle, GNU PIC, groff, ps2pdf, shellcheck) and
  for other platforms skip themselves.

The toolchain requests `apps/dejavu-fonts`: the node sizes the overlap
tests check follow the font metrics, and without a font the `plain` and
`triangle` shapes fail them.

These pytest tests are deselected, because they hardcode things this
build lacks:

- `test_1648` (gif), `test_1648_1` (bmp, ico, jpe, jpeg, jpg, tif,
  tiff), `test_2609` (gif), `test_2712` (jpe) and `test_2732` (jpg,
  `png:cairo:gdk`, `jpg:cairo:gd`) render to formats that come from the
  libgd and GDK plugins, which are not built (no libgd in the tree,
  and `library/gdk-pixbuf` is not requested).
- `test_2241` and `test_gvmap_add_coordinate` need a triangulation
  library (GTS), which the tree does not package; upstream marks both
  as expected failures on Rocky Linux for the same reason.
- `test_2798` builds upstream's examples with the exported CMake
  config after clearing `LD_LIBRARY_PATH`, so the linker cannot find
  the libraries `libgvc` needs in `$DESTDIR`.

`ci/tests.py` does not run: it checks which tools and plugins each of
upstream's CI images is expected to build, keyed on `/etc/os-release`.
The book says the suite gives no meaningful results.

## Workarounds

Build toolchains do not run the plugin trigger, so recipes that render
with `dot` at build time (`devel/gi-docgen`, `library/librsvg`) register
the plugins in a private `GVBINDIR` with `dot -c`.

## License

Graphviz is EPL-2.0, and its generated Bison parsers carry
GPL-3.0-or-later with the Bison exception. The VPSC solver and parts of
`neatogen` are CPL-1.0 and `randomkit.h` is MIT; they link only into
the neato layout plugin and tools in `apps/graphviz`.

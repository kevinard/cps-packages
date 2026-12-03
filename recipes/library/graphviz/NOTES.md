# library/graphviz

- Upstream: https://graphviz.org/ (repository: https://gitlab.com/graphviz/graphviz)
- Releases: https://gitlab.com/graphviz/graphviz/-/releases
- Source: GitLab's archive of the `16.1.2` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/graphviz.html#graphviz

Graphviz 16 renamed `libcgraph.so.10` and `libxdot.so.5`, so their users
need a rebuild (`docs/blfs-migration.md`).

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

None run. The book says the suite gives no meaningful results, and
neither upstream suite can run with the published packages:

- The pytest suite in `tests/` and `ci/tests.py` (what upstream's CI
  runs against an installed Graphviz) imports `pexpect` in its shared
  `tests/gvtest.py`, so no module loads without it, and
  `test_regression.py`, nearly all of its tests, also imports Pillow.
  The tree has no recipe for `pexpect`, its dependency `ptyprocess`, or
  Pillow. With those published, run it against `$DESTDIR` with `PATH`,
  `LD_LIBRARY_PATH`, `PKG_CONFIG_PATH`, `TCLLIBPATH` and a private
  `GVBINDIR` pointing there.
- The C++ tests (`-Dwith_cxx_tests=ON`, run by `ctest`) need Catch2,
  RapidXML and SVG++, which the tree does not package either.

## Workarounds

Build toolchains do not run the plugin trigger, so recipes that render
with `dot` at build time (`devel/gi-docgen`, `library/librsvg`) register
the plugins in a private `GVBINDIR` with `dot -c`.

## License

Graphviz is EPL-2.0, and its generated Bison parsers carry
GPL-3.0-or-later with the Bison exception. The VPSC solver and parts of
`neatogen` are CPL-1.0 and `randomkit.h` is MIT; they link only into
the neato layout plugin and tools in `apps/graphviz`.

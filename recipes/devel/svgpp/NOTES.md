# devel/svgpp

- Upstream: https://github.com/svgpp/svgpp (documentation:
  http://svgpp.org/)
- Releases: https://github.com/svgpp/svgpp/releases
- Source: GitHub's archive of the `v1.3.1` tag; the release has no
  tarball of its own.

Written for this tree as a test dependency of `library/graphviz`, whose
C++ tests parse its SVG output with SVG++; no book page.

## Build

Header-only, on Boost: the script copies `include/svgpp` and
`include/exboost` to `/usr/include`. `INSTALL` names only `svgpp`, but
with Boost 1.71 and later `svgpp/utility/boost_parameter_fixed.hpp`
includes the `exboost` copy of Boost.Parameter. Revision 1.3.1-1 lacked
it, so Graphviz's tests failed to compile. The package requires
`library/boost` for the Boost headers it includes. It works with any
XML parser; `devel/rapidxml-ns` is the one Graphviz uses.

## Tests

Upstream's CMake project in `src/` builds the tests together with a
rendering demo that needs AGG, Skia or Qt, and its tests link the
GoogleTest and RapidXML NS copies in `third_party/`. The script instead
does what `src/test/CMakeLists.txt` does, with the compiler directly,
against `devel/googletest` and `devel/rapidxml-ns`:

- compiles each public header on its own (`CheckHeadersAutonomy`;
  the XML parser adapters in `policy/xml` are excluded, as upstream
  does), and
- builds and runs `ParserGTest`, the suite upstream's CI runs, from the
  sources its `add_executable` lists.

Both compile against the installed headers, so a header missing from
the package fails the build.

`FullParseTest` is not run: it is a tool that parses an SVG file given
on the command line, not a test.

# devel/rapidxml-ns

- Upstream: https://github.com/svgpp/rapidxml_ns
- Releases: https://github.com/svgpp/rapidxml_ns/tags
- Source: GitHub's archive of the `v1.13.2` tag; upstream publishes no
  release tarball.

RapidXML NS is the SVG++ project's fork of RapidXML 1.13 with XML
namespace support. Written for this tree as a test dependency of
`library/graphviz` (whose C++ tests look for
`rapidxml_ns/rapidxml_ns.hpp`) and `devel/svgpp`; no book page. Plain
RapidXML, from SourceForge, is a different header that neither needs.

## Build

Header-only. The script installs the three headers in
`/usr/include/rapidxml_ns`, as Debian's `libsvgpp-dev` does, and
`manual.html`.

## Tests

`tests/` holds RapidXML's original test programs, adapted to the fork.
Its top-level `Makefile` prints a summary but always succeeds, so the
script runs each program's own `build` and `run` targets, which fail
the build on any failed check. Eleven of the thirteen programs run:

- `test_comparative` is left out: it compares against the original
  `rapidxml.hpp`, which the fork does not ship.
- `test_speed` is left out: it is a benchmark against bundled 2006
  copies of pugxml and TinyXML, which no longer compile.

Two fixes to the test data:

- `test_nodes` checks that `\r\n` survives in an attribute value and a
  DOCTYPE. Upstream's `.gitattributes` (`* text=auto`) normalized those
  fixtures to LF, so the script restores the CR in
  `simple_attributes.xml` and `simple_doctype.xml`.
- `test_non_comparative` parses the W3C conformance files listed in
  `filelist.txt`. The script comments out (with `;`, the list's own
  syntax) thirteen documents that are well-formed XML but not
  namespace-well-formed: names with several colons, a leading colon or
  undeclared prefixes. The fork rejects them by design; the list comes
  from the original RapidXML.

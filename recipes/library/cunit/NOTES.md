# library/cunit

- Upstream: https://cunit.sourceforge.net/
- Releases: https://sourceforge.net/projects/cunit/files/CUnit/
- Source: the project's SourceForge release, as Arch and Fedora use. 2.1-3
  (2014) is the last release.

## Build

Packaged for the libsepol and libsemanage test suites. The tarball has no
`configure`, only `configure.in`, so the script runs `autoreconf -fi`.
Shared library only. The HTML manual, which installs to `/usr/doc`, is
dropped; the man page and the report DTD/XSL files in `/usr/share/CUnit`
ship.

## Tests

The internal test program (`--enable-test`) compiles test hooks into the
library, so it builds in a copy of the tree, statically, and never ships.
It exits 0 whatever happens, so the script checks its `Failures: 0` line.

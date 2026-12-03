# devel/expect

- Upstream: https://core.tcl-lang.org/expect/
- Releases: https://sourceforge.net/projects/expect/files/Expect/
- Source: the project's SourceForge files.
- Book: LFS 13.1-systemd, section 8.18 (`docs/lfs-packages.tsv`)

## Patches

- `0001-expect-5-45-4-gcc15-1.patch`: LFS's patch. Fedora's C99 fixes
  plus LFS's own C23 fixes (parameter lists on old-style declarations),
  so Expect builds with GCC 15's default C23 mode. It patches `configure`
  directly rather than `configure.in`. The C99 part was submitted long ago
  to an inactive upstream; the C23 part was not submitted.

## Build

The recipe publishes `library/expect` (`libexpect5.45.4.so`, headers and
the Tcl package files) and `devel/expect` (the programs).

The `sed` on `SHLIB_LD` gives the library a `DT_SONAME`, and the library
moves from `/usr/lib/expect5.45.4/` to `/usr/lib`, with a link left at
the old path for Tcl's package loader. CONTRIBUTING.md wants shared
libraries in `/usr/lib` with a `DT_SONAME` so CPS can generate their
dependencies.

`mkpasswd` and its man page are removed: `apps/whois` provides
`mkpasswd`, as in canopa-linux's LFS continuation, so the two packages
install together (`docs/blfs-migration.md`).

## Tests

`make test` does not fail on test failures, so the script greps its log
for failure counts, `Test file error` and `FAILED` lines and fails the
build on any.

# devel/tcl

- Upstream: https://www.tcl-lang.org/
- Releases: https://sourceforge.net/projects/tcl/files/Tcl/
- Source: the project's SourceForge files.
- Book: LFS 13.1-systemd, section 8.17 (`docs/lfs-packages.tsv`)

## Build

The recipe publishes `library/tcl` (`libtcl8.6.so`, the bundled packages,
headers, `*Config.sh` and stub archives) and `devel/tcl` (`tclsh`).

A `sed` on the Makefile gives `libtcl8.6.so` the SONAME `libtcl8.6.so`,
the one existing LFS consumers use. The rest follows LFS: the
`*Config.sh` files are rewritten to point at installed paths, the private
headers are installed, `tclsh` links to `tclsh8.6`, and `Thread.3` is
renamed to `Tcl_Thread.3`.

## Tests

The full suite does not run (`docs/lfs-migration.md`):

- `make test-tcl` runs only selected offline language suites (append,
  basic, binary, dict, encoding, expr, format, list, lindex, lset,
  namespace, regexp, string, subst). Network channel tests are left out
  because of the sandbox's socket policy.
- `make test-packages` runs the bundled packages, skipping `thread-17.6`
  and `thread-17.7` (reason not recorded) and the tdbc MySQL, ODBC and
  PostgreSQL files, which need external database clients. Native SQLite
  stays enabled.

Some Tcl test directories do not return a failing exit status, so the
script also greps the log for a non-zero pass count and for failures,
test file errors and unknown options.

# library/sqlite

- Upstream: https://www.sqlite.org/
- Releases: https://www.sqlite.org/download.html
- Source: sqlite.org's autoconf amalgamation tarball.
- Book: none followed. The LFS inventory maps LFS 13.1-systemd section
  8.52 (SQLite) to this recipe, but the recipe predates the LFS import and
  builds its own way.

The recipe publishes `library/sqlite` (libsqlite3, headers,
`sqlite3.pc`) and `apps/sqlite` (the `sqlite3` shell). CPS itself links
`libsqlite3.so.0`.

## Build

The script compiles the amalgamation with `cc` instead of running
`configure`: `sqlite3.c` becomes `libsqlite3.so.0` with column metadata,
FTS5 and R*Tree enabled, and `shell.c` becomes `sqlite3`. It writes
`sqlite3.pc` from `sqlite3.pc.in` with `sed` and writes the license
blessing into `/usr/share/licenses/sqlite/LICENSE`. Why it avoids the
autoconf build is not recorded.

## Tests

Only a smoke test: the new shell creates a table in memory and reads a
row back. The amalgamation tarball has no test suite.

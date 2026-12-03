# library/aalib

- Upstream: https://aa-project.sourceforge.net/
- Releases: https://sourceforge.net/projects/aa-project/files/aa-lib/
- Source: the project's SourceForge files.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/aalib.html#aalib

## Build

The recipe publishes `library/aalib` (the library, headers, `aalib.m4`,
the info manual and section 3 man pages) and `apps/aalib` (the demo and
utility programs).

The `sed`s are the book's. They quote the `AM_PATH_AALIB` definition in
`aalib.m4`, replace the X font, use `getmaxx`/`getmaxy` instead of
ncurses internals, add missing includes, and return a value from
`rawmode_init`, so the old code builds with current ncurses and GCC.
`autoconf` regenerates `configure` afterwards, hence `build/autotools`.

## Tests

None: the book supplies no test suite.

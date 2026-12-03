# library/aspell

- Upstream: https://aspell.net/
- Releases: https://ftp.gnu.org/gnu/aspell/
- Source: ftp.gnu.org.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/aspell.html#aspell

## Build

The recipe publishes `library/aspell` (the libraries, headers, data,
translations and documentation) and `apps/aspell` (the programs and their
man pages).

As the book does, `/usr/lib/aspell` links to `aspell-0.60`, the HTML
manuals are installed, and the `ispell` and `spell` wrapper scripts go to
`/usr/bin`. No dictionary is included.

## Tests

Not run yet. Upstream ships a standalone suite in `test/` with its own
Makefile, not wired to `make check`. It builds a private install and
needs the `aspell6-en-2018.04.16-0` dictionary tarball.

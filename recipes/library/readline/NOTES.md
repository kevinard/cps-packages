# library/readline

- Upstream: https://www.gnu.org/software/readline/
- Releases: https://ftp.gnu.org/gnu/readline/
- Source: ftp.gnu.org.
- Book: LFS 13.1-systemd, section 8.12 (Readline)

## Build

Readline is part of the compiler loop (`build/base`'s runtime closure),
so it requests `build/base` with `bootstrap=#true`; see
`docs/bootstrap.md`.

The `sed` edits are the book's: they stop the install from renaming old
libraries to `.old`, drop the hard-coded library search path (rpath) from
the shared library link, and patch `input.c`. `make SHLIB_LIBS="-lncursesw"` links the library against
ncursesw, as the book does.

## Tests

None run.

# library/python-flit-core

- Upstream: https://flit.pypa.io/ (https://github.com/pypa/flit)
- Releases: https://pypi.org/project/flit-core/
- Source: PyPI

Converted from Canopa's LFS 13.1-systemd build, not from a BLFS draft.

## Build

pytest and testpath are built from this package (pytest through
packaging), so the toolchain requests them with `bootstrap=#true`
(docs/bootstrap.md).

## Tests

pytest runs `tests_core` against the staged tree. The tests run only
when pytest is in the toolchain: a first build without it prints a note
instead. Nothing is deselected.

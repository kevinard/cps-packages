# library/python-wheel

- Upstream: https://wheel.readthedocs.io/ (https://github.com/pypa/wheel)
- Releases: https://pypi.org/project/wheel/
- Source: PyPI

Converted from Canopa's LFS 13.1-systemd build, not from a BLFS draft.

## Build

pytest and setuptools are built from this package, so the toolchain
requests them with `bootstrap=#true` (docs/bootstrap.md). setuptools is
for `test_bdist_wheel.py`, which imports the `wheel.bdist_wheel` shim.

## Tests

pytest runs `tests` against the staged tree; `pyproject.toml`'s
`testpaths` names a `test` directory that does not exist. The tests run
only when pytest is in the toolchain: a first build without it prints a
note instead. Nothing is deselected.

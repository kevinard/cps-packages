# library/python-packaging

- Upstream: https://packaging.pypa.io/ (https://github.com/pypa/packaging)
- Releases: https://pypi.org/project/packaging/
- Source: PyPI

Converted from Canopa's LFS 13.1-systemd build, not from a BLFS draft.

## Build

pytest is built from this package, and hypothesis, pretend and tomli-w
build and test with pytest, so the toolchain requests all four with
`bootstrap=#true` (docs/bootstrap.md).

## Tests

pytest runs upstream's suite against the staged tree, then the property
tests in `tests/property`, which upstream makes opt-in (`-m property`).
Each part runs only when the toolchain has what it imports:

- without pytest (a first build), no tests run and a note says so;
- without pretend or tomli-w, the modules that import them are ignored:
  `test_manylinux.py`, `test_musllinux.py`, `test_pylock.py`,
  `test_tags.py`, `test_version.py`, and `test_specifiers.py`, which
  imports `test_version.py`;
- without hypothesis, the property tests do not run.

Once canopa publishes them, the recipe is stale and `--bump-stale`
rebuilds it with the whole suite.

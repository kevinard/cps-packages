# library/python-trove-classifiers

- Upstream: https://github.com/pypa/trove-classifiers
- Releases: https://pypi.org/project/trove-classifiers/
- Source: PyPI
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-dependencies.html#trove-classifiers

## Build

- A `sed` comments out the `calver` lines in `setup.py` and sets
  `version="2026.6.1.19"` instead. The tree has no calver package.
- pytest is built from this package, so the toolchain requests
  `library/python-pytest` with `bootstrap=#true` (docs/bootstrap.md).

## Tests

The tests run only when pytest is in the toolchain. The first build has
none and prints a note instead; once canopa publishes pytest, the recipe
is stale and `--bump-stale` rebuilds it with the tests
(docs/blfs-migration.md, "Test inputs").

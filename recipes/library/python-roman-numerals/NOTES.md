# library/python-roman-numerals

- Upstream: https://github.com/aa-turner/roman-numerals/
- Releases: https://pypi.org/project/roman-numerals/
- Source: PyPI
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-dependencies.html#roman-numerals

## Build

It builds with the tree's flit-core, newer than its `<4` cap: with
`--no-build-isolation`, pip does not check build requirements
(docs/blfs-migration.md).

## Tests

Plain pytest against the built wheel in a venv. canopa-linux's pytest
recording plugin and review script are gone.

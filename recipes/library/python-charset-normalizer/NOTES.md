# library/python-charset-normalizer

- Upstream: https://github.com/jawah/charset_normalizer
- Releases: https://pypi.org/project/charset-normalizer/
- Source: PyPI
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-dependencies.html#charset-normalizer

## Build

It builds with the tree's setuptools, newer than its `<82.1` cap: with
`--no-build-isolation`, pip does not check build requirements
(docs/blfs-migration.md).

## Tests

Plain pytest against the built wheel in a venv. canopa-linux's pytest
recording plugin and review script are gone.

# library/python-pytest-asyncio

- Upstream: https://github.com/pytest-dev/pytest-asyncio
- Releases: https://pypi.org/project/pytest-asyncio/
- Source: PyPI

Written for this tree as a test dependency of `library/python-pytest-mock`
(docs/blfs-migration.md, "Test inputs"); no book page.

## Tests

pytest runs against the built wheel in a venv, without `tests/hypothesis`:
it needs hypothesis, which the tree does not package.

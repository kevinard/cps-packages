# library/python-pytest-asyncio

- Upstream: https://github.com/pytest-dev/pytest-asyncio
- Releases: https://pypi.org/project/pytest-asyncio/
- Source: PyPI

Written for this tree as a test dependency of `library/python-pytest-mock`
(docs/blfs-migration.md, "Test inputs"); no book page.

## Tests

pytest runs the whole suite against the built wheel in a venv.
`library/python-hypothesis` is a bootstrap request (hypothesis needs
pytest-xdist, whose filelock needs pytest-asyncio), so `tests/hypothesis`
runs only when hypothesis is present and is ignored otherwise.

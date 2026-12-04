# library/python-tomli-w

- Upstream: https://github.com/hukkin/tomli-w
- Releases: https://pypi.org/project/tomli-w/
- Source: GitHub's archive of the `1.2.0` tag. The PyPI sdist leaves out
  the tests.

Written for this tree as a test dependency of `library/python-packaging`;
no book page.

## Tests

pytest runs `tests/` against the built wheel in a venv. The tests parse
their output with tomli, which Python ships as `tomllib`; a one-line
`tomli` module on `PYTHONPATH` re-exports it, so the tree needs no tomli
package. pytest-randomly and pytest-cov, in upstream's test requirements,
are left out: they shuffle the order and measure coverage.

# library/python-jaraco-path

- Upstream: https://github.com/jaraco/jaraco.path
- Releases: https://pypi.org/project/jaraco.path/
- Source: PyPI

Written for this tree as a test dependency of `library/python-setuptools`,
whose test fixtures import it; no book page.

## Build

setuptools with setuptools-scm, which takes the version from the sdist's
`PKG-INFO`.

## Tests

pytest runs the tests and doctests against the built wheel in a venv. The
Windows and macOS tests skip themselves.

# library/python-pytest-home

- Upstream: https://github.com/jaraco/pytest-home
- Releases: https://pypi.org/project/pytest-home/
- Source: PyPI

Written for this tree as a test dependency of `library/python-setuptools`;
no book page.

## Build

setuptools with setuptools-scm, which takes the version from the sdist's
`PKG-INFO`.

## Tests

pytest runs the tests and doctests against the built wheel in a venv. The
test runs `git config`, so the toolchain requests `devel/git`.

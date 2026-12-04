# library/python-jaraco-collections

- Upstream: https://github.com/jaraco/jaraco.collections
- Releases: https://pypi.org/project/jaraco.collections/
- Source: PyPI

Written for this tree as a dependency of `library/python-jaraco-test`,
which `library/python-setuptools` tests with; no book page.

## Build

setuptools with setuptools-scm, which takes the version from the sdist's
`PKG-INFO`. The build also names coherent.licensed, which the tree does
not package (see `library/python-jaraco-context`).

## Tests

pytest runs the tests and doctests against the built wheel in a venv.

# library/python-path

- Upstream: https://github.com/jaraco/path
- Releases: https://pypi.org/project/path/
- Source: PyPI

Written for this tree as a test dependency of `library/python-setuptools`,
whose test fixtures import it; no book page.

## Build

setuptools with setuptools-scm, which takes the version from the sdist's
`PKG-INFO`. The build also names coherent.licensed, which the tree does
not package (see `library/python-jaraco-context`).

## Tests

pytest runs the tests and doctests against the built wheel in a venv,
with more-itertools. The appdirs test skips itself: the tree does not
package appdirs. The Windows tests skip themselves.

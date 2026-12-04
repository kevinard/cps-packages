# library/python-jaraco-functools

- Upstream: https://github.com/jaraco/jaraco.functools
- Releases: https://pypi.org/project/jaraco.functools/
- Source: PyPI

Written for this tree for `library/python-jaraco-test` and
`library/python-jaraco-text`, which `library/python-setuptools` tests
with; no book page.

## Build

setuptools with setuptools-scm, which takes the version from the sdist's
`PKG-INFO`. The build also names coherent.licensed, which the tree does
not package (see `library/python-jaraco-context`).

## Tests

pytest runs the tests and doctests against the built wheel in a venv,
with jaraco.classes, as upstream's test extra lists.

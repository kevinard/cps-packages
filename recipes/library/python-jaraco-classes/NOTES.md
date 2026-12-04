# library/python-jaraco-classes

- Upstream: https://github.com/jaraco/jaraco.classes
- Releases: https://pypi.org/project/jaraco.classes/
- Source: PyPI

Written for this tree as a test dependency of
`library/python-jaraco-functools`; no book page.

## Build

setuptools with setuptools-scm, which takes the version from the sdist's
`PKG-INFO`.

## Tests

pytest runs the doctests, upstream's only tests, against the built wheel
in a venv.

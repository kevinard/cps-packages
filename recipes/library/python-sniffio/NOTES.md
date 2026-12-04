# library/python-sniffio

- Upstream: https://github.com/python-trio/sniffio
- Releases: https://pypi.org/project/sniffio/
- Source: PyPI

Written for this tree as a dependency of `library/python-trio`; no book
page.

## Build

setuptools with setuptools-scm, which takes the version from the sdist's
`PKG-INFO`.

## Tests

pytest runs the tests the package ships (`--pyargs sniffio`) against the
built wheel in a venv, with upstream's `-W error`. `test_curio` skips
itself on Python 3.12 and later.

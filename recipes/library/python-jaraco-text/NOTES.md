# library/python-jaraco-text

- Upstream: https://github.com/jaraco/jaraco.text
- Releases: https://pypi.org/project/jaraco.text/
- Source: PyPI

Written for this tree for `library/python-jaraco-collections`, which
`library/python-jaraco-test` needs; no book page.

## Build

setuptools with setuptools-scm, which takes the version from the sdist's
`PKG-INFO`. The build also names coherent.licensed, which the tree does
not package (see `library/python-jaraco-context`). The optional `inflect`
extra is not packaged.

## Tests

pytest runs the tests and doctests against the built wheel in a venv.
The doctests of the `show-newlines.py` and `strip-prefix.py` scripts are
not collected: they import typer and inflect, which the tree does not
package.

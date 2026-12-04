# library/python-jaraco-test

- Upstream: https://github.com/jaraco/jaraco.test
- Releases: https://pypi.org/project/jaraco.test/
- Source: PyPI

Written for this tree as a test dependency of `library/python-setuptools`;
no book page.

## Build

setuptools with setuptools-scm, which takes the version from the sdist's
`PKG-INFO`. The build also names coherent.licensed, which the tree does
not package (see `library/python-jaraco-context`).

## Tests

pytest runs the tests and doctests against the built wheel in a venv.
The two network tests skip themselves: the sandbox has no network. The
git fixture doctests run `git`, so the toolchain requests `devel/git`.

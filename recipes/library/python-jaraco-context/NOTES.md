# library/python-jaraco-context

- Upstream: https://github.com/jaraco/jaraco.context
- Releases: https://pypi.org/project/jaraco.context/
- Source: PyPI

Written for this tree for `library/python-jaraco-test` and
`library/python-jaraco-text`, which `library/python-setuptools` tests
with; no book page.

## Build

setuptools with setuptools-scm, which takes the version from the sdist's
`PKG-INFO`. The build also names coherent.licensed, a setuptools plugin
that writes `LICENSE` from the license expression when the sdist has
none. The sdist ships `LICENSE`, so the build does not need it, and the
tree does not package it: installed, it would warn in every other
setuptools build. backports.tarfile applies only to Python before 3.12.

## Tests

pytest runs the tests and doctests against the built wheel in a venv,
without:

- `conftest.py` (`--noconftest`, and `--ignore` for the doctest
  collection): it imports portend, which the tree does
  not package, for an HTTP server fixture.
- the `tarball` doctest, which downloads from that server, and the
  `repo_context` doctest, which clones from GitHub through jaraco.test
  fixtures.

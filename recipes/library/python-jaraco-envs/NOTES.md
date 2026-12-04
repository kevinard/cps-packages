# library/python-jaraco-envs

- Upstream: https://github.com/jaraco/jaraco.envs
- Releases: https://pypi.org/project/jaraco.envs/
- Source: PyPI

Written for this tree as a test dependency of `library/python-setuptools`;
no book page.

## Build

setuptools with setuptools-scm, which takes the version from the sdist's
`PKG-INFO`. Upstream's metadata also requires tox, which only `ToxEnv`
runs, as a command; the tree does not package tox, and the manifest
leaves it out.

## Tests

pytest runs the tests and doctests against the built wheel in a venv,
creating virtualenv and venv environments. The `VirtualEnv` class doctest
is deselected: it installs a package from PyPI.

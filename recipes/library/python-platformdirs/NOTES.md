# library/python-platformdirs

- Upstream: https://github.com/tox-dev/platformdirs
- Releases: https://pypi.org/project/platformdirs/
- Source: PyPI

Written for this tree as a dependency of `library/python-virtualenv`; no
book page.

## Patches

- `0001-drop-python-sbom-hook.patch`: drops the python-sbom hatch hook,
  which only adds a CycloneDX SBOM to the wheel. python-sbom needs a newer
  hatchling and three packages the tree lacks. Local, not for upstream.
- `0002-optional-coverage.patch`: `tests/test_testing.py` imports
  coverage, which the tree does not package, only to save a child
  process's coverage data. The patch makes the import optional so the
  module's tests run. Local.

## Build

hatchling with hatch-vcs, which takes the version from the sdist's
`PKG-INFO`, and hatch-fancy-pypi-readme.

## Tests

pytest runs against the built wheel in a venv, with pytest-mock.
`tests/test_comp_with_appdirs.py` is not run: it compares with appdirs,
which the tree does not package.

# library/python-discovery

- Upstream: https://github.com/tox-dev/python-discovery
- Releases: https://pypi.org/project/python-discovery/
- Source: PyPI

Written for this tree as a dependency of `library/python-virtualenv`; no
book page.

## Patches

- `0001-drop-python-sbom-hook.patch`: drops the custom hatch hook in
  `hatch_build.py`, which only loads python-sbom's hook to add a CycloneDX
  SBOM to the wheel. python-sbom needs a newer hatchling and three
  packages the tree lacks. Local, not for upstream.
- `0002-optional-vermin.patch`: `tests/test_py_info_collect.py` imports
  vermin, which the tree does not package, for one test. The patch moves
  the import into that test with `importorskip`, so the rest of the
  module runs. Local.

## Build

hatchling with hatch-vcs, which takes the version from the sdist's
`PKG-INFO`, and hatch-fancy-pypi-readme.

## Tests

pytest runs against the built wheel in a venv, with pytest-mock and
setuptools. `test_script_parses_down_to_python27` skips itself without
vermin. Tests for Windows, PyPy and GraalPy skip themselves.

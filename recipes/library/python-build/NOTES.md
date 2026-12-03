# library/python-build

- Upstream: https://github.com/pypa/build
- Releases: https://pypi.org/project/build/
- Source: PyPI
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-modules.html#pypa-build

`library/python-setuptools-scm` requests this package with
`bootstrap=#true` for its tests (docs/blfs-migration.md, "Test inputs").

## Tests

pytest runs against the built wheel in a venv, without:

- `tests/test_integration.py` and the `network` and `isolated` markers:
  they download packages, or install build requirements from an index.
- `tests/test_env.py::test_virtualenv_no_wheel_flag`: it imports
  virtualenv, which the tree does not package.

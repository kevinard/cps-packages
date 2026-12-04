# library/python-virtualenv

- Upstream: https://github.com/pypa/virtualenv
- Releases: https://pypi.org/project/virtualenv/
- Source: PyPI

Written for this tree as a test dependency of `library/python-setuptools`,
`library/python-build`, `library/python-poetry-core` and
`library/python-jaraco-envs`; no book page.

## Patches

- `0001-drop-python-sbom-hook.patch`: drops the custom hatch hook in
  `hatch_build.py`, which only loads python-sbom's hook to add a CycloneDX
  SBOM to the wheel. python-sbom needs a newer hatchling and three
  packages the tree lacks. Local, not for upstream.

## Build

hatchling with hatch-vcs, which takes the version from the sdist's
`PKG-INFO`, and hatch-fancy-pypi-readme. The package ships upstream's
embedded pip and setuptools wheels, which seed new environments without
a network, as every distribution's package does; `THIRD-PARTY-NOTICES.md`
is installed with the license.

## Tests

pytest runs `tests` with `--int`, in parallel with pytest-xdist, against
the built wheel in a venv, as upstream's `tox.toml` does. It uses
pytest-mock, pytest-timeout, time-machine and setuptools.
`PYTHONIOENCODING=utf-8` is set by hand: pytest-env, which would set it
from `pyproject.toml`, is not packaged. The hypothesis property tests are
deselected by upstream's default `-m 'not property'`. Activation tests
for shells the toolchain lacks (fish, csh, nushell, PowerShell, xonsh)
skip themselves.

- The recipe allows inet sockets: the index and periodic update tests
  serve on loopback.
- pytest starts with Python's default SIGINT handler restored. A build
  launched as a background job of a non-interactive shell inherits an
  ignored SIGINT, Python then keeps it ignored, and the interrupt tests
  (and the virtualenv processes they start) fail.
- `tests/integration/test_zipapp.py` is not run: it downloads the wheels
  it bundles into the zipapp.
- `tests/unit/test_util.py::test_cross_device_shared_cache_keeps_group_during_copy`
  is deselected: it chowns a directory to a supplementary group, which
  the sandbox's user namespace does not map.

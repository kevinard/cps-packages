# library/python-filelock

- Upstream: https://github.com/tox-dev/filelock
- Releases: https://pypi.org/project/filelock/
- Source: PyPI

Written for this tree as a dependency of `library/python-virtualenv`; no
book page.

## Patches

- `0001-drop-python-sbom-hook.patch`: drops the python-sbom hatch hook,
  which only adds a CycloneDX SBOM to the wheel. python-sbom needs a newer
  hatchling and three packages the tree lacks. Local, not for upstream.

## Build

hatchling with hatch-vcs, which takes the version from the sdist's
`PKG-INFO`, and hatch-fancy-pypi-readme. virtualenv, which
`tests/test_installed_package.py` uses, needs this package, so the
toolchain requests `library/python-virtualenv` with `bootstrap=#true`
(docs/bootstrap.md).

## Tests

pytest runs against the built wheel in a venv, with pytest-asyncio,
pytest-mock and pytest-timeout. `tests/test_installed_package.py` runs
only when virtualenv is in the toolchain: the first build has none and
leaves it out; once canopa publishes virtualenv, the recipe is stale and
`--bump-stale` rebuilds it with that test.

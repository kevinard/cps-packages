# library/python-poetry-core

- Upstream: https://github.com/python-poetry/poetry-core
- Releases: https://pypi.org/project/poetry-core/
- Source: PyPI
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-dependencies.html#poetry-core

## Build

poetry-core builds tomlkit, which hatchling needs, so it is in the build
closure of pytest and of most Python packages. The toolchain requests
pytest, pytest-mock, build, tomli-w and virtualenv, which depend on it
through that closure, with `bootstrap=#true` (docs/bootstrap.md).

## Tests

The tests run only when those five are in the toolchain: a first build
without them prints a note instead; once canopa publishes them, the
recipe is stale and `--bump-stale` rebuilds it with the tests. pytest
runs against the built wheel in a venv, with the test group of
upstream's `pyproject.toml`: pytest-mock, build, setuptools, tomli-w,
virtualenv and trove-classifiers, and git for the VCS tests. The
integration tests are left out, as upstream does without
`--integration`: they install build requirements from an index.

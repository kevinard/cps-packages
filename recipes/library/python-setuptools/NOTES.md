# library/python-setuptools

- Upstream: https://setuptools.pypa.io/ (https://github.com/pypa/setuptools)
- Releases: https://pypi.org/project/setuptools/
- Source: PyPI

Converted from Canopa's LFS 13.1-systemd build, not from a BLFS draft.

## Tests

Upstream's suite cannot run, so the script only checks that the staged
`setuptools` imports. The root `conftest.py` loads
`setuptools.tests.fixtures`, which imports `jaraco.path` and `path`, so
pytest collects nothing without them. The test modules also need
`jaraco.envs` (with virtualenv), `jaraco.test`, `filelock`, `ini2toml`
and `tomli-w`, and upstream's test extra lists pytest-timeout,
pytest-home, pytest-subprocess and pytest-xdist. None of these is in the
tree. With jaraco.path and path packaged, pytest could at least collect
the suite and run the modules that need nothing else.

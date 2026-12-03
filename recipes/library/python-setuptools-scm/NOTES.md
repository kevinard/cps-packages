# library/python-setuptools-scm

- Upstream: https://github.com/pypa/setuptools-scm/
- Releases: https://pypi.org/project/setuptools-scm/
- Source: PyPI
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-dependencies.html#setuptools_scm

## Patches

- `0001-setuptools-scm-10-1-2-vcs22-warning-checks-1.patch`: vcs-versioning
  2.2 deprecates the `tag_regex` parameter and configuration key, so two
  tests see an extra `DeprecationWarning`. The patch makes them expect it.
  From canopa-linux; its header records no upstream status.

## Build

pytest and `build` are built from this package, so the toolchain requests
`library/python-pytest` and `library/python-build` with `bootstrap=#true`
(docs/bootstrap.md). The tests need git, so it also requests `devel/git`.

## Tests

The tests run only when pytest and `build` are in the toolchain. The first
build has neither and prints a note instead; once canopa publishes them,
the recipe is stale and `--bump-stale` rebuilds it with the tests
(docs/blfs-migration.md, "Test inputs"). When they run:

- `addopts` is overridden without `--strict-config`, and the unknown
  config option warning is ignored: pytest-timeout and pytest-xdist are
  not packaged, and strict config rejects their settings.
- `test_regressions.py::test_pip_download` and
  `test_integration.py::test_xmlsec_download_regression` are deselected:
  they download packages.

tomli and typing-extensions, which its metadata lists, apply only to
older Pythons and are not requested.

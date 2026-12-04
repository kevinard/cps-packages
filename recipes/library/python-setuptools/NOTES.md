# library/python-setuptools

- Upstream: https://setuptools.pypa.io/ (https://github.com/pypa/setuptools)
- Releases: https://pypi.org/project/setuptools/
- Source: PyPI

Converted from Canopa's LFS 13.1-systemd build, not from a BLFS draft.

## Build

The toolchain requests the test dependencies with `bootstrap=#true`: each
is built with setuptools, and this recipe is staged, so stage 1 has none
of them (docs/bootstrap.md).

## Tests

pytest runs upstream's suite, doctests included, against the source tree
in a venv that has the built wheel, in parallel with pytest-xdist. It
needs jaraco.path, path, jaraco.envs, jaraco.test, virtualenv, build,
filelock, ini2toml, tomli-w, pytest-timeout, pytest-home,
pytest-subprocess and pytest-xdist, so it runs only when all of them are
in the toolchain: stages 1 and 2 print a note instead, and once canopa
publishes them, the recipe is stale and `--bump-stale` rebuilds it with
the tests. Left out:

- tests marked `uses_network`: they download packages;
- `test_mixed_site_and_non_site` and
  `test_namespace_package_installed_and_cwd`: pip downloads setuptools
  into an isolated build environment;
- `test_safeguarded_from_errors`: pip 26.3, which virtualenv seeds,
  reports backend warnings as `BuildBackendWarning`, so the
  `SetuptoolsDeprecationWarning` text the test looks for is absent;
- `tools/finalize.py` and `tools/vendored.py`, release scripts that
  import jaraco.develop and jaraco.packaging;
- the integration tests, which upstream runs only with `--integration`;
- pytest-perf, which upstream lists for its performance checks,
  jaraco.develop, jaraco.packaging and coverage are not packaged. The
  recipe deletes pytest.ini's filter for a coverage warning, since pytest
  rejects a filter whose module it cannot import.

With every dependency present: 1140 passed, 26 skipped, 9 xfailed and 6
xpassed.

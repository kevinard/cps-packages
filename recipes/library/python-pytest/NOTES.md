# library/python-pytest

- Upstream: https://docs.pytest.org/en/latest/ (https://github.com/pytest-dev/pytest)
- Releases: https://pypi.org/project/pytest/
- Source: PyPI
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-modules.html#pytest

pytest's build closure (iniconfig, pathspec, pluggy, pygments,
setuptools-scm, tomlkit, trove-classifiers, vcs-versioning) requests this
package with `bootstrap=#true` and runs its tests once canopa has
published it (docs/blfs-migration.md, "Test inputs").

## Patches

- `0001-pytest-optional-test-deps.patch`: a local Canopa patch, not
  submitted. Canopa builds pytest before attrs, whose build and tests need
  pytest, and does not package hypothesis, which builds with maturin.
  Three test modules import them, so collection fails without them; the
  patch skips the tests that use them instead.

## Tests

The full suite runs against the built wheel in a venv, with
`library/python-xmlschema` in the toolchain. Before it, a one-line check
confirms that an unprivileged process can create a POSIX semaphore
(`multiprocessing.Lock`); it comes from canopa-linux.

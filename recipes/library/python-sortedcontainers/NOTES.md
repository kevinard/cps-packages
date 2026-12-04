# library/python-sortedcontainers

- Upstream: https://github.com/grantjenks/python-sortedcontainers
- Releases: https://pypi.org/project/sortedcontainers/
- Source: GitHub's archive of the `v2.4.0` tag. The PyPI sdist leaves out
  the tests.

Written for this tree as a dependency of `library/python-hypothesis` and
`library/python-trio`; no book page.

## Patches

- `0001-drop-setup-py-test-command.patch`: a local patch, not submitted
  (upstream has made no release since 2021). `setup.py` imports
  `setuptools.command.test`, which setuptools 72 removed, for a
  `setup.py test` command that runs tox. The patch drops the command.

## Tests

pytest runs with upstream's `tox.ini` settings: the tests in `tests/`
and the doctests of the modules and of `docs/*.rst`. The tests import the
package from the source tree (`tests/context.py`), which is the same
pure-Python code as the wheel. The benchmark and plotting scripts are
ignored by that configuration, as upstream intends.

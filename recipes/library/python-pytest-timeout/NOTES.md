# library/python-pytest-timeout

- Upstream: https://github.com/pytest-dev/pytest-timeout
- Releases: https://pypi.org/project/pytest-timeout/
- Source: PyPI

Written for this tree as a test dependency of `library/python-setuptools`,
`library/python-setuptools-scm`, `library/python-vcs-versioning` and the
new test dependencies they need; no book page.

## Tests

pytest runs against the built wheel in a venv, with pexpect for the
debugger tests, as upstream's `tox.ini` does. The ipdb and pydevd cases
are marked xfail upstream; the pytest-cov test skips itself.

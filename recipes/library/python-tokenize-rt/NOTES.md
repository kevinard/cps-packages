# library/python-tokenize-rt

- Upstream: https://github.com/asottile/tokenize-rt
- Releases: https://pypi.org/project/tokenize-rt/
- Source: GitHub's archive of the `v6.2.0` tag. The PyPI sdist leaves out
  the tests.

Written for this tree as a test dependency of
`library/python-time-machine`, whose `migrate` command uses it; no book
page.

## Tests

pytest runs `tests/` against the built wheel in a venv, from a copy of
`tests/` and `testing/resources/` outside the source tree so that it
imports the installed module.

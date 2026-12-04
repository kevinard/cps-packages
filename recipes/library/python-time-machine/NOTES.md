# library/python-time-machine

- Upstream: https://github.com/adamchainz/time-machine
- Releases: https://pypi.org/project/time-machine/
- Source: GitHub's archive of the `3.6.0` tag. The PyPI sdist leaves out
  the tests.

Written for this tree as a test dependency of `library/python-structlog`;
no book page.

## Build

setuptools builds the `_time_machine` C extension.

## Tests

pytest runs `tests/` against the built wheel in a venv, with upstream's
test dependencies but coverage and pytest-randomly: freezegun and
python-dateutil for the CLI migration tests, hypothesis for the fuzz
tests, and `system/tzdata` for the zoneinfo tests. The migrate command
imports tokenize-rt (upstream's `cli` extra), so the toolchain requests
`library/python-tokenize-rt` too; the package does not require it.

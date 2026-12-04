# library/python-attrs

- Upstream: https://github.com/python-attrs/attrs
- Releases: https://pypi.org/project/attrs/
- Source: PyPI

Written for this tree as a dependency of `library/python-outcome` and
`library/python-trio`, and a test dependency of `library/python-pytest`
and `library/python-hypothesis`; no book page.

## Build

hatchling builds it with the hatch-vcs and hatch-fancy-pypi-readme
plugins. hatch-vcs takes the version from the sdist's `PKG-INFO`.

hypothesis runs its attrs tests against this package, so the toolchain
requests `library/python-hypothesis` with `bootstrap=#true`
(docs/bootstrap.md).

## Tests

pytest runs upstream's suite against the built wheel in a venv. Its
`conftest.py` imports hypothesis, so the tests run only when hypothesis is
in the toolchain: a first build without it prints a note instead.

- `tests/test_3rd_party.py` skips itself: cloudpickle is not packaged.
- `tests/test_slots.py` leaves out its pympler size checks: pympler is not
  packaged.
- `tests/test_mypy.yml` is not collected (it needs pytest-mypy-plugins),
  and `tests/test_pyright.py` skips itself without pyright.

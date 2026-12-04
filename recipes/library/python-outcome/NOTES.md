# library/python-outcome

- Upstream: https://github.com/python-trio/outcome
- Releases: https://pypi.org/project/outcome/
- Source: PyPI

Written for this tree as a dependency of `library/python-trio`; no book
page.

## Tests

pytest runs `tests/` against the built wheel in a venv, with
pytest-asyncio for the async tests (upstream sets `asyncio_mode =
strict`). `tests/type_tests.py` is a mypy input, not a pytest module.

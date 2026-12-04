# library/python-ini2toml

- Upstream: https://github.com/abravalheri/ini2toml
- Releases: https://pypi.org/project/ini2toml/
- Source: PyPI

Written for this tree as a test dependency of `library/python-setuptools`,
whose tests use its lite translator; no book page.

## Patches

- `0001-tests-without-tomli.patch`: the tests parse TOML with tomli, which
  Python ships as `tomllib` since 3.11; the patch falls back to it.
  `tests/test_examples.py` also validates each translation with
  validate-pyproject, which the tree does not package; without it, the
  examples are still translated and compared with the expected TOML, and
  only the schema validation is skipped. Local.

## Build

setuptools with setuptools-scm, which takes the version from the sdist's
`PKG-INFO`. The package requires configupdater, tomlkit and tomli-w, the
`all` extra, so both the full and the lite translator work. Upstream's
metadata asks for configupdater below 4; the tree has 4.1, which changes
one formatting detail (see Tests). The experimental pyproject-fmt extra
is not packaged.

## Tests

pytest runs the tests and the doctests in `src` against the built wheel
in a venv. `addopts` is overridden without upstream's pytest-cov options:
pytest-cov is not packaged. Deselected:

- `tests/test_cli.py::test_auto_formatting`: it needs pyproject-fmt.
- `tests/plugins/test_pytest.py::test_pytest[convert0-multiline-addopts]`:
  it expects the leading newline of a multiline value, which
  configupdater 4 no longer keeps; the parsed TOML differs only in that
  newline.

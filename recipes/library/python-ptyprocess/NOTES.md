# library/python-ptyprocess

- Upstream: https://github.com/pexpect/ptyprocess
- Releases: https://pypi.org/project/ptyprocess/
- Source: PyPI

Written for this tree as a dependency of `library/python-pexpect`,
which `library/graphviz`'s tests import; no book page.

## Patches

- `0001-use-pep-621-metadata.patch`: flit_core 4 no longer reads the
  `[tool.flit.metadata]` table of the 0.7.0 `pyproject.toml`; the patch
  moves the metadata to `[project]`. Backported from upstream commit
  c7fcf9ea, which is not in a release yet.
- `0002-remove-unittest-makesuite.patch`: `tests/test_invalid_binary.py`
  calls `unittest.makeSuite`, removed in Python 3.13, at import time.
  Backported from upstream commit a4431297, not in a release yet.

## Tests

The full pytest suite runs against the built wheel in a venv. Two
spawn tests drive `bc`, so the toolchain requests `devel/bc`.

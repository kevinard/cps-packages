# library/python-pytest-subprocess

- Upstream: https://github.com/aklajnert/pytest-subprocess
- Releases: https://pypi.org/project/pytest-subprocess/
- Source: PyPI

Written for this tree as a test dependency of `library/python-setuptools`;
no book page.

## Patches

- `0001-optional-anyio.patch`: `tests/test_asyncio.py` imports anyio,
  which the tree does not package, for `test_anyio` alone. The patch moves
  the import into that test with `importorskip`, so the other asyncio
  tests run. Local.

## Tests

pytest runs against the built wheel in a venv, with the plugins and
modules upstream's test extra lists: pytest-asyncio, pytest-rerunfailures,
pytest-timeout, docutils and Pygments. The venv's `bin` leads `PATH`:
the README example runs `python`, which the toolchain does not provide.

- `test_anyio` skips itself without anyio.
- `tests/test_subprocess.py::test_check_call` is deselected: it expects
  the `CalledProcessError` message of Python 3.14 and older, and 3.15
  no longer quotes the command.

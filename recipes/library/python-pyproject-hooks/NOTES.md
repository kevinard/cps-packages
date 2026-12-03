# library/python-pyproject-hooks

- Upstream: https://github.com/pypa/pyproject-hooks
- Releases: https://pypi.org/project/pyproject-hooks/
- Source: PyPI
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-dependencies.html#pyproject-hooks

## Patches

- `0001-pyproject-hooks-1-2-0-python315-path-check-1.patch`: the check
  that a requested path lies inside the source tree used
  `os.path.commonprefix`, which is deprecated in Python 3.15 and accepts
  sibling directories that share a prefix. The patch uses
  `os.path.commonpath` instead. From canopa-linux; its header records no
  upstream status.

## Tests

The full pytest suite runs against the built wheel in a venv, with
`library/python-testpath`, a test dependency written for this tree.

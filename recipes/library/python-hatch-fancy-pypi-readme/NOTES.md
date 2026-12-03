# library/python-hatch-fancy-pypi-readme

- Upstream: https://github.com/hynek/hatch-fancy-pypi-readme
- Releases: https://pypi.org/project/hatch-fancy-pypi-readme/
- Source: PyPI
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-dependencies.html#hatch-fancy-pypi-readme

## Tests

pytest runs against the built wheel in a venv, without
`tests/test_end_to_end.py`: those tests run `python -m build` in an
isolated environment, and pip cannot download hatchling offline.

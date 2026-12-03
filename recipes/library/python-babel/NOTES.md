# library/python-babel

- Upstream: https://babel.pocoo.org/ (https://github.com/python-babel/babel)
- Releases: https://pypi.org/project/Babel/
- Source: PyPI
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-dependencies.html#babel

## Tests

The full pytest suite runs against the built wheel in a venv. The tests use
Python's `zoneinfo`, so the toolchain requests `system/tzdata`; without it
they fail. canopa-linux's inline pytest plugin, review script and evidence
copies were replaced by a plain `pytest` run.

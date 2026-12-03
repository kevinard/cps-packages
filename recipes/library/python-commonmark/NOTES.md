# library/python-commonmark

- Upstream: https://github.com/rtfd/commonmark.py
- Releases: https://pypi.org/project/commonmark/
- Source: PyPI
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-dependencies.html#commonmark

## Build

The toolchain requests `library/python-setuptools`, the build backend,
which the imported recipe lacked.

## Tests

The unit tests run under pytest and the CommonMark spec tests run with
`run_spec_tests.py`, both against the built wheel in a venv. canopa-linux's
pytest recording plugin and review script are gone.

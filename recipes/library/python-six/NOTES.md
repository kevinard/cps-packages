# library/python-six

- Upstream: https://github.com/benjaminp/six
- Releases: https://pypi.org/project/six/
- Source: PyPI
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-modules.html#six

## Build

The toolchain requests `library/python-setuptools`, the build backend,
which the imported recipe lacked.

## Tests

Plain pytest against the built wheel in a venv. canopa-linux's pytest
recording plugin and review script are gone.

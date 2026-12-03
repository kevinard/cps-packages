# library/python-semantic-version

- Upstream: https://github.com/rbarrois/python-semanticversion
- Releases: https://pypi.org/project/semantic-version/
- Source: PyPI
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-dependencies.html#semantic_version

## Build

The toolchain requests `library/python-setuptools`, the build backend,
which the imported recipe lacked.

## Tests

Plain pytest against the built wheel in a venv. canopa-linux's pytest
recording plugin and review script are gone.

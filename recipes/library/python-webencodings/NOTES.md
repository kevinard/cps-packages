# library/python-webencodings

- Upstream: https://github.com/SimonSapin/python-webencodings
- Releases: https://pypi.org/project/webencodings/
- Source: PyPI for the release. A second source pins `LICENSE` from the
  upstream repository (`gsnedders/python-webencodings` at commit
  `fa2cb5d7`, through `raw.githubusercontent.com`), which the script
  installs as the package's license text, because the 0.5.1 sdist ships
  no license file.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-dependencies.html#webencodings

## Build

The toolchain requests `library/python-setuptools`, the build backend,
which the imported recipe lacked.

## Tests

`webencodings/tests.py` runs under plain pytest against the built wheel in
a venv. canopa-linux's pytest recording plugin and review script are gone.

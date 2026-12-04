# library/python-distlib

- Upstream: https://github.com/pypa/distlib
- Releases: https://pypi.org/project/distlib/
- Source: PyPI

Written for this tree as a dependency of `library/python-virtualenv`; no
book page.

## Build

The package ships upstream's prebuilt Windows script launchers
(`distlib/*.exe`), as every distribution's package does: distlib reads
them as data when it writes scripts for a Windows target.

## Tests

`tests/test_all.py` runs upstream's unittest suite against the source
tree, with the environment its `tox.ini` sets. `SKIP_ONLINE=1` skips the
tests that reach PyPI, and `SKIP_EXT_PACKAGE_DATA=1` the ones that need
extension package data upstream does not ship.

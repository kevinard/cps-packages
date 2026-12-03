# library/python-imagesize

- Upstream: https://github.com/shibukawa/imagesize_py
- Releases: https://pypi.org/project/imagesize/
- Source: PyPI. The recipe also pins
  `canopa-imagesize-filelike-1240x826.jpg`, a test image checked in next
  to it (see Patches).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-dependencies.html#imagesize

## Patches

- `0001-imagesize-1-4-1-offline-filelike-fixture-1.patch`:
  `test_get_filelike` downloads a 1240x826 JPEG from a news site. The patch
  opens the checked-in `test/images/canopa-imagesize-filelike-1240x826.jpg`
  through a `file:` URL instead, so the test runs offline. From
  canopa-linux; its header records no upstream status.

## Build

The toolchain requests `library/python-setuptools`, the build backend,
which the imported recipe lacked.

## Tests

Plain pytest against the built wheel in a venv. canopa-linux's pytest
recording plugin and review script are gone.

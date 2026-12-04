# library/python-pyudev

- Upstream: https://github.com/pyudev/pyudev
- Releases: https://pypi.org/project/pyudev/
- Source: GitHub's archive of the `v0.24.5` tag. The PyPI sdist leaves
  out `tests/conftest.py`, `tests/_constants.py` and the test helper
  packages, so its tests cannot run.

Written for this tree as a test dependency of `library/libwacom`; no
book page.

## Build

pyudev loads libudev with ctypes, so the manifest requires
`library/systemd`, which ships it, explicitly.

## Tests

pytest runs against the built wheel in a venv, with Hypothesis. Only
`tests/test_errorcheckers.py` and `tests/test_util.py` run; in the
latter, the tests that sample tty and block devices skip themselves.
The other modules cannot run in the build sandbox:

- `test_core.py`, `test_device.py`, `test_discover.py` and
  `test_enumerate.py` sample devices from sysfs and the udev database
  (`udevadm info --export-db`); the sandbox's `/sys` is empty and there
  is no udev database.
- `test_monitor.py`, `test_observer.py` and
  `test_observer_deprecated.py` open a monitor on the uevent netlink
  socket, which the sandbox does not provide, and pick devices from the
  udev database.

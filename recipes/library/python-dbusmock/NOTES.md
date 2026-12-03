# library/python-dbusmock

- Upstream: https://github.com/martinpitt/python-dbusmock
- Releases: https://pypi.org/project/python-dbusmock/
- Source: PyPI

Written for this tree as a test dependency of `library/libei`,
`library/upower` and `library/polkit`; no book page.

## Build

setuptools with setuptools-scm, which takes the version from the sdist's
`PKG-INFO`. The package requires `library/python-dbus`, and also
`library/python-gobject` (the logind and systemd templates import
`gi.repository.GLib`) and `system/dbus` (`DBusTestCase` starts
`dbus-daemon`), as Fedora's package does.

## Tests

pytest runs against the built wheel in a venv. Every test starts private
session and system buses with `dbus-daemon` from `system/dbus`. The
toolchain also requests `system/systemd` for `busctl`, which the README
examples call, and `apps/glib` for `gdbus`.

- Template tests whose client tool is not in the toolchain skip
  themselves: bluetoothctl, mmcli, nmcli, notify-send, ofono's scripts,
  pkcheck, powerprofilesctl, upower. The logind and timedated tests need
  `/run/systemd/system` and skip too. upower and polkit request this
  package for their own tests, so they cannot be in its toolchain.
- `tests/test_api_pytest.py::test_dbusmock_test_template` is deselected:
  it runs `upower` without checking that it exists.
- `SKIP_STATIC_CHECKS=1` skips pylint, mypy and the other linters, as
  upstream's CI does everywhere but Fedora.

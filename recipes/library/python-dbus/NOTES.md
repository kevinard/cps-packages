# library/python-dbus

- Upstream: https://gitlab.freedesktop.org/dbus/dbus-python
- Releases: https://dbus.freedesktop.org/releases/dbus-python/
- Source: freedesktop.org's release directory.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-modules.html#dbus-python

## Build

The toolchain requests `build/meson` directly: `library/python-meson-python`
did not declare its runtime requirements at the time, so meson and ninja
never arrived through it.

## Tests

`test/run-test.sh` runs inside `dbus-run-session` against the staged
package. canopa-linux's private Python prefix, pytest observer and notice
installer, which existed only in its VM, are gone.

## Workarounds

The build root is read-only, so the staged payload goes first on
`PYTHONPATH` instead of being copied into the root.

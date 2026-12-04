# library/python-libevdev

- Upstream: https://gitlab.freedesktop.org/libevdev/python-libevdev
- Releases: https://pypi.org/project/libevdev/
- Source: PyPI

Written for this tree as a test dependency of `library/libwacom`; no
book page. The PyPI name is `libevdev`; the recipe is named
`python-libevdev` so it does not collide with the C library,
`library/libevdev`.

## Build

The module loads `libevdev.so.2` with ctypes, so the manifest requires
`library/libevdev` explicitly.

## Tests

The full pytest suite runs against the built wheel in a venv. The tests
that create a uinput device need root and skip themselves.

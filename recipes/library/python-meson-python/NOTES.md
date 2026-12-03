# library/python-meson-python

- Upstream: https://github.com/mesonbuild/meson-python
- Releases: https://pypi.org/project/meson-python/
- Source: PyPI (two URL forms of the same file).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-dependencies.html#meson_python

## Patches

- `0001-meson-python-0-20-0-865aa6138ab5522b3bee540b64d78ca87c4cec2a-abi3-multiarch.patch`:
  upstream commit 865aa613 ("adjust regexp to extract ABI from extension
  filename", meson-python issue #875). It lets stable-ABI extension file
  names carry a multiarch tuple; the script's patch log name
  (`python315-abi3-multiarch-patch.log`) ties it to Python 3.15. Upstream,
  not in 0.20.0.

## Build

- The toolchain requests `build/meson`; without it meson-python finds no
  `meson` executable.
- The manifest declares the runtime requirements from meson-python's own
  metadata: meson, packaging, pyproject-metadata and Python.

## Tests

The full pytest suite runs against the staged package. The `mocker`
fixture needs `library/python-pytest-mock` and the CMake subproject test
needs `build/cmake`; without them 11 tests error.

## Workarounds

The build root is read-only, so the staged payload goes first on
`PYTHONPATH` and `PATH` instead of being copied into the root.

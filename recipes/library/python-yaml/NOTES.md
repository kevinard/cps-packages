# library/python-yaml

- Upstream: https://pyyaml.org/ (https://github.com/yaml/pyyaml)
- Releases: https://pypi.org/project/PyYAML/
- Source: PyPI
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-modules.html#PyYAML

## Build

Built with the LibYAML bindings (`library/libyaml`, `library/python-cython`
in the toolchain). Before the tests, the script checks that the staged
module reports `__with_libyaml__` and provides `CLoader` and `CDumper`.

## Tests

The full pytest suite runs against the staged package, as the book tests
the installed distribution.

## Workarounds

The build root is read-only, so the staged payload goes first on
`PYTHONPATH` and `PATH` instead of being copied into the root.

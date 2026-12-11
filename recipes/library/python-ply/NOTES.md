# library/python-ply

- Upstream: https://github.com/dabeaz/ply (archived)
- Releases: https://pypi.org/project/ply/
- Source: PyPI. 3.11 is the last release; upstream now asks projects to
  vendor the code instead.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/python-ply

Not on any group's list: written by the audio group because libcamera's
Mojo IPC code generator imports `ply` at build time.

## Build

Wheel built with setuptools and installed with `--ignore-installed`.
The release has no license file; the BSD-3-Clause text is cut from the
README.

## Tests

`test/testyacc.py` runs against the installed copy. `test/testlex.py`
runs against the source tree with bytecode writing on: its optimize
tests check that Python wrote `.pyc` files, and importing the installed
copy would write them into the package.
The script first replaces `TestCase.assert_` (removed in Python 3.12)
with `assertTrue` in the two test files, and drops the `debug_override`
argument (removed from `importlib.util.cache_from_source`) in
`testyacc.py`.

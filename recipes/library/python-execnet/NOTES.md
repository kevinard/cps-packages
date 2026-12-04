# library/python-execnet

- Upstream: https://github.com/pytest-dev/execnet
- Releases: https://pypi.org/project/execnet/
- Source: PyPI

Written for this tree as a dependency of `library/python-pytest-xdist`;
no book page.

## Build

hatchling with hatch-vcs, which takes the version from the sdist's
`PKG-INFO`.

## Tests

pytest runs `testing/` against the built wheel in a venv, with
pytest-timeout for the 20-second limit `tox.ini` sets, as upstream's
`tox.ini` does. The recipe allows inet sockets: the socket gateway tests
start a server on loopback. The ssh tests skip themselves without a
`--gx` specification, the PyPy and Jython ones without those
interpreters, and the gevent and eventlet execution models without those
modules, which the tree does not package. One test skips itself without
`ps`.

`PYTHONDONTWRITEBYTECODE`, which the script exports for the build, is
unset for the tests: `test_dont_write_bytecode` checks that a gateway
writes bytecode by default.
`testing/test_gateway.py::TestBasicGateway::test_remote_exec_module_is_removed`
is deselected: it deletes the module file it sent, so every
parametrization after the first reimports the cached module, and
`inspect` can no longer read its source.

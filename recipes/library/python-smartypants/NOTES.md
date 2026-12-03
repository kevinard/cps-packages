# library/python-smartypants

- Upstream: https://github.com/justinmayer/smartypants.py
- Releases: https://pypi.org/project/smartypants/
- Source: PyPI
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-dependencies.html#smartypants

## Build

The toolchain requests `library/python-setuptools`, the build backend,
which the imported recipe lacked.

## Tests

pytest runs against the built wheel in a venv, with `library/python-docutils`
and `library/python-pygments` in the toolchain. `tests/test_cli.py` runs
`./smartypants` from the source tree, so the script first copies the
venv's `smartypants` command over the sdist's copy (a `#!/usr/bin/env
python` script); the CLI tests then run the installed wheel.
canopa-linux's pytest recording plugin and review script are gone.

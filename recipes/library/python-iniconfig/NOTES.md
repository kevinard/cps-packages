# library/python-iniconfig

- Upstream: https://github.com/pytest-dev/iniconfig
- Releases: https://pypi.org/project/iniconfig/
- Source: PyPI
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-dependencies.html#iniconfig

## Build

pytest is built from this package, so the toolchain requests
`library/python-pytest` with `bootstrap=#true` (docs/bootstrap.md).

## Tests

The tests run only when pytest is in the toolchain. The first build has
none and prints a note instead; once canopa publishes pytest, the recipe
is stale and `--bump-stale` rebuilds it with the tests
(docs/blfs-migration.md, "Test inputs").

# library/python-jinja2

- Upstream: https://jinja.palletsprojects.com/ (https://github.com/pallets/jinja)
- Releases: https://pypi.org/project/Jinja2/
- Source: PyPI

Converted from Canopa's LFS 13.1-systemd build, not from a BLFS draft.

## Build

pip installs with `--ignore-installed`, so a toolchain that already has
Jinja2 does not leave the package empty.

pytest's build closure reaches this package (pytest, setuptools-scm,
git, gnupg2, openldap, cyrus-sasl, systemd), so the toolchain requests
`library/python-pytest` with `bootstrap=#true` (docs/bootstrap.md).

## Tests

pytest runs upstream's suite against the staged tree. The tests run only
when pytest is in the toolchain: a first build without it prints a note
instead. `tests/test_async.py` and `tests/test_async_filters.py` are
ignored: they import trio at the top, and the tree has no trio, so their
asyncio cases do not run either.

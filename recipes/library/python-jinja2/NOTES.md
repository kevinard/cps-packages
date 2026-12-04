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
trio's tests need pytest, so `library/python-trio` is a bootstrap request
too.

## Tests

pytest runs upstream's suite against the staged tree. The tests run only
when pytest is in the toolchain: a first build without it prints a note
instead. `tests/test_async.py` and `tests/test_async_filters.py` import
trio at the top, so without trio they are ignored, asyncio cases
included, and a note says so; once canopa publishes trio, the recipe is
stale and `--bump-stale` rebuilds it with them.

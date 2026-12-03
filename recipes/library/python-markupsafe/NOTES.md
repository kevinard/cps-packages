# library/python-markupsafe

- Upstream: https://markupsafe.palletsprojects.com/ (https://github.com/pallets/markupsafe)
- Releases: https://pypi.org/project/MarkupSafe/
- Source: PyPI

Converted from Canopa's LFS 13.1-systemd build, not from a BLFS draft.

## Build

pip installs with `--ignore-installed`, so a toolchain that already has
MarkupSafe does not leave the package empty.

pytest's build closure reaches this package (pytest, setuptools-scm,
git, gnupg2, openldap, cyrus-sasl, systemd, jinja2), so the toolchain
requests `library/python-pytest` with `bootstrap=#true`
(docs/bootstrap.md).

## Tests

pytest runs upstream's suite against the staged tree, so both the pure
Python and the compiled `_speedups` paths are tested. The tests run only
when pytest is in the toolchain: a first build without it prints a note
instead. Nothing is deselected. `test_ext_init` skips itself when the
session fixture has the pure Python implementation active.

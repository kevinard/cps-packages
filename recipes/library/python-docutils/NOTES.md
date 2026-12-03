# library/python-docutils

- Upstream: https://docutils.sourceforge.io/
- Releases: https://pypi.org/project/docutils/
- Source: PyPI
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-modules.html#docutils

## Build

The toolchain requests `library/python-flit-core`, docutils' build
backend, which the imported recipe lacked.

pip installs with `--ignore-installed`, so a toolchain that already has
docutils does not leave the package empty.

## Tests

`test/alltests.py` runs, as the book does.

## License

Most files are under docutils' own public domain dedication, which has
no SPDX identifier (`LicenseRef-Docutils-Public-Domain`; `COPYING.rst`
is installed). The exceptions are BSD-2-Clause, plus BSD-3-Clause from
SmartyPants in `smartquotes.py`; `_roman_numerals.py` is public domain
or 0BSD. The GPL-3.0 `rst.el` is not installed.

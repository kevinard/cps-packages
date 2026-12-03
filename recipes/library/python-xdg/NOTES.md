# library/python-xdg

- Upstream: https://freedesktop.org/wiki/Software/pyxdg/
- Releases: https://pypi.org/project/pyxdg/
- Source: PyPI
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-modules.html#pyxdg

## Patches

- `0001-pyxdg-0-28-python3-14-fixes-1.patch`: BLFS's patch, from upstream
  commits 275865e6, 9291d419 and 63033ac3 (applied upstream). It fixes
  problems with Python 3.12 and 3.14 (`imp` is gone, `ast.Str` is replaced
  by `ast.Constant`) and keeps the code working on Python 3.15.
- `0002-pyxdg-0-28-shared-mime-info-2-5-1-tests-1.patch`: from
  canopa-linux. With shared-mime-info 2.5.1, `text/x-python` inherits from
  `text/x-cython`, which inherits from `text/plain`; the patch updates
  `test_mime.py`'s inheritance check to match. Its header records no
  upstream status.

## Tests

pytest runs against the built wheel in a venv. As the book expects,
`test_get_type` and `test_get_type2` fail, so a `-k` expression deselects
those two and keeps the other `test_get_type_by_*` tests.
canopa-linux's review hooks and evidence steps are gone.

## Workarounds

The MIME tests need a compiled shared-mime-info database, and build
toolchains do not run its trigger. The script copies
`/usr/share/mime/packages` into a private directory, runs
`update-mime-database` there, and points `XDG_DATA_DIRS` at it.

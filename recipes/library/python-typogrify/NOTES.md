# library/python-typogrify

- Upstream: https://github.com/justinmayer/typogrify
- Releases: https://pypi.org/project/typogrify/
- Source: PyPI
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-dependencies.html#typogrify

canopa-linux had not finished this package, so it has no published build
to take library dependencies from (docs/blfs-migration.md).

## Tests

pytest runs the doctests in `typogrify/filters.py` and the titlecase tests
in `typogrify/packages/titlecase/tests.py`, with deprecation warnings
ignored.

# library/python-elementpath

- Upstream: https://github.com/sissaschool/elementpath
- Releases: https://pypi.org/project/elementpath/
- Source: PyPI

Written for this tree as a test dependency of `library/python-xmlschema`
(docs/blfs-migration.md, "Test inputs"); no book page.

## Tests

The `unittest` suite runs against the built wheel in a venv. The collation
tests need the `en_US`, `de_DE` and `it_IT` UTF-8 locales, and Canopa's
glibc lacks `it_IT`, so the script compiles all three with `localedef`
into a private directory and points `LOCPATH` at it.

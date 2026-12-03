# library/python-packaging

- Upstream: https://packaging.pypa.io/ (https://github.com/pypa/packaging)
- Releases: https://pypi.org/project/packaging/
- Source: PyPI

Converted from Canopa's LFS 13.1-systemd build, not from a BLFS draft.

## Patches

- `0001-packaging-optional-test-deps.patch`: a local Canopa patch, not
  submitted. Canopa does not package pretend or tomli-w, two test-only
  dependencies. Five test modules import them at the top, and
  `test_specifiers.py` imports `test_version.py`, so collection fails
  without them. The patch makes the imports optional and skips the tests
  that use them: `test_compare_other` (version), four tests in `test_tags.py`,
  `test_get_musl_version`, the two `pretend.raiser` cases of
  `test_glibc_version_string_confstr_fail` (manylinux), and
  `test_toml_roundtrip` (pylock, tomli-w).

## Build

pytest is built from this package, so the toolchain requests
`library/python-pytest` with `bootstrap=#true` (docs/bootstrap.md).

## Tests

pytest runs upstream's suite against the staged tree. The tests run only
when pytest is in the toolchain: a first build without it prints a note
instead. `tests/property` is ignored: it imports hypothesis, which the
tree lacks, and upstream's `-m "not property"` deselects it by default
anyway. The tests the patch skips are listed under Patches.

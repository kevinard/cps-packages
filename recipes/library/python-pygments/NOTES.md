# library/python-pygments

- Upstream: https://pygments.org/ (https://github.com/pygments/pygments)
- Releases: https://pypi.org/project/Pygments/
- Source: PyPI
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-modules.html#pygments

## Build

pytest is built from this package, so the toolchain requests
`library/python-pytest` with `bootstrap=#true` (docs/bootstrap.md).
wcag-contrast-ratio's tests need pytest, so
`library/python-wcag-contrast-ratio` is a bootstrap request too.

## Tests

The tests run only when pytest is in the toolchain. The first build has
none and prints a note instead; once canopa publishes pytest, the recipe
is stale and `--bump-stale` rebuilds it with the tests
(docs/blfs-migration.md, "Test inputs"). `tests/contrast`, which checks
the styles' contrast with wcag-contrast-ratio, runs the same way once
canopa publishes that package; until then it is ignored and a note says
so.

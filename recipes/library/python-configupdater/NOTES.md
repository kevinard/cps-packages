# library/python-configupdater

- Upstream: https://github.com/pyscaffold/configupdater
- Releases: https://pypi.org/project/ConfigUpdater/
- Source: PyPI

Written for this tree for `library/python-ini2toml`, whose full
translator and tests use it; no book page.

## Build

hatchling with hatch-vcs, which takes the version from the sdist's
`PKG-INFO`.

## Tests

The full pytest suite runs against the built wheel in a venv.

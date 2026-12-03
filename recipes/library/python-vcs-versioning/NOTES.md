# library/python-vcs-versioning

- Upstream: https://github.com/pypa/setuptools-scm
- Releases: https://pypi.org/project/vcs-versioning/
- Source: PyPI
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-dependencies.html#vcs_versioning

## Patches

- `0001-vcs-versioning-2-2-4-generated-exports-1.patch`: sorts the
  `__all__` list in the template for generated version files, moving
  `__commit_id__` and `commit_id` into order. From canopa-linux; its header
  records neither the reason nor an upstream status.

## Build

pytest is built from this package, so the toolchain requests
`library/python-pytest` with `bootstrap=#true` (docs/bootstrap.md). The
tests need git, so it also requests `devel/git`.

## Tests

The tests run only when pytest is in the toolchain. The first build has
none and prints a note instead; once canopa publishes pytest, the recipe
is stale and `--bump-stale` rebuilds it with the tests
(docs/blfs-migration.md, "Test inputs"). `addopts` is overridden without
`--strict-config`, and the unknown config option warning is ignored:
pytest-timeout and pytest-xdist are not packaged, and strict config
rejects their settings.

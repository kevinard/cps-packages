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

pytest, pytest-timeout and pytest-xdist are built from this package, so
the toolchain requests them with `bootstrap=#true` (docs/bootstrap.md).
The tests need git, so it also requests `devel/git`.

## Tests

The tests run only when pytest, pytest-timeout and pytest-xdist are all in
the toolchain. A first build without them prints a note instead; once
canopa publishes them, the recipe is stale and `--bump-stale` rebuilds it
with the tests (docs/blfs-migration.md, "Test inputs"). They run in
parallel with pytest-xdist, under upstream's `addopts` and the per-test
timeout its configuration sets.

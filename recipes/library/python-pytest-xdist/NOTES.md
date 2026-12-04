# library/python-pytest-xdist

- Upstream: https://github.com/pytest-dev/pytest-xdist
- Releases: https://pypi.org/project/pytest-xdist/
- Source: PyPI

Written for this tree as a test dependency of `library/python-setuptools`,
`library/python-setuptools-scm`, `library/python-vcs-versioning` and
`library/python-virtualenv`; no book page.

## Patches

- `0001-loadgroup-node-ids.patch`: pytest 9.2 builds node IDs from a
  structured `_id` and ignores writes to `_nodeid`, so `--dist=loadgroup`
  lost its group suffix and spread every group over all workers. Backport
  of upstream commit 8f83805569c1 (pytest-dev/pytest-xdist#1386), merged
  after 3.8.0; drop it with the next release.

## Build

setuptools with setuptools-scm, which takes the version from the sdist's
`PKG-INFO`. The optional psutil and setproctitle integrations are not
packaged.

## Tests

pytest runs `testing/` against the built wheel in a venv, with filelock,
as upstream's test extra lists. The recipe allows inet sockets: a warning
test opens a loopback socket. The psutil test skips itself. Two tests are
deselected because they expect pytest 9.1's internals:

- `testing/test_remote.py::test_remote_usage_prog` reads
  `Config._parser`, which pytest 9.2 no longer has.
- `testing/test_newhooks.py::TestCrashItem::test_handlecrashitem_one`
  matches a short summary line that pytest 9.2 now ends with the failure
  reason.

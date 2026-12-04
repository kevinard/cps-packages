# library/python-pexpect

- Upstream: https://github.com/pexpect/pexpect
- Releases: https://pypi.org/project/pexpect/
- Source: PyPI

Written for this tree as a test dependency of `library/graphviz`, whose
shared `tests/gvtest.py` imports it; no book page.

## Patches

- `0001-tests-avoid-forkserver.patch`: Python 3.14 made forkserver the
  default multiprocessing start method on Linux, and the stdin and
  socket tests start processes that cannot be pickled. The patch makes
  them fork. Backported from upstream commit 456bc10d, not in a release
  yet.

## Tests

The pytest suite runs against the built wheel in a venv. The socket
tests serve on loopback, so the recipe allows inet sockets. The
toolchain requests the tools some tests run: `openssl rand`
(`system/openssl`), `man sleep` (`system/man-db`) and `which`
(`apps/which`).
`test_replwrap.py::REPLWrapTestCase::test_zsh` is deselected: it drives
zsh, whose recipe (`apps/zsh`) is not published yet.

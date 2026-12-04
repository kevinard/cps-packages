# library/python-trio

- Upstream: https://github.com/python-trio/trio
- Releases: https://pypi.org/project/trio/
- Source: PyPI

Written for this tree as a test dependency of `library/python-jinja2`,
whose async tests import it; no book page.

## Build

The sandbox allows loopback IPv4 and IPv6 sockets for the socket tests.
The toolchain requests `system/iana-etc` for the protocol and service
lookups of `test_socket.py`, and `library/python-yaml` for
`tools/test_sync_requirements.py`.

## Tests

pytest runs the tests the package ships (`--pyargs trio`) against the
built wheel in a venv, the way upstream's `ci.sh` does: with
`--run-slow`, and with `pyproject.toml`'s addopts minus its `-p
trio._tests.pytest_plugin`, which is loaded after the
`_trio_check_attrs_aliases` plugin from `tests/`. Loaded first, it
imports trio before that plugin wraps `attrs.field`, and
`test_pyright_recognizes_init_attributes` fails.

- `--skip-optional-imports`, upstream's switch for this, skips the
  modules whose optional imports the tree does not package:
  `test_ssl.py` and `test_dtls.py` (pyOpenSSL, trustme), and
  `tools/test_gen_exports.py` (astor). The parts of `test_exports.py`
  that run jedi, pylint or mypy skip themselves too, and
  `test_ki.py`'s async_generator case.
- `-m 'not redistributors_should_skip'` deselects the tests upstream
  marks for redistributors: they check the exported symbols with static
  analysis tools.
- `test_threads.py::test_named_thread_os` and
  `test_has_pthread_setname_np` are deselected: trio finds
  `pthread_setname_np` with `ctypes.util.find_library`, which needs the
  ldconfig cache that build toolchains do not have.

## Workarounds

pytest starts from `python3 -c` after restoring Python's SIGINT handler.
A shell starts its background jobs with SIGINT ignored, the sandbox keeps
that disposition, and Python then installs no `KeyboardInterrupt`
handler. The tests that send themselves SIGINT (`ki_self`) then spin
forever: `test_cancelled.py::test_reason_delayed_ki` hung a test build
started with `&`.

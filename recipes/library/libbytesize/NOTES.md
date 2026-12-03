# library/libbytesize

- Upstream: https://github.com/storaged-project/libbytesize
- Releases: https://github.com/storaged-project/libbytesize/releases
- Source: the GitHub release asset. Two test-only inputs come from PyPI:
  `polib` 1.2.0 (https://pypi.org/project/polib/) and `pocketlint` 0.26
  (https://pypi.org/project/pocketlint/).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libbytesize.html

## Build

The recipe publishes `library/libbytesize` (the library, headers, Python
bindings and translations, which require `library/python`) and
`apps/libbytesize-tools` (`bscalc` and its man page).

## Tests

`make check` runs with `polib` and `pocketlint` unpacked into a private
directory on `PYTHONPATH`; the tree packages neither. The translation
canary test imports `pocketlint`, which needs `packaging`, so the
toolchain requests `library/python-packaging`. On failure the script
prints `tests/test-suite.log` so the cause shows in the build log.

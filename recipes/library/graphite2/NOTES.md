# library/graphite2

- Upstream: https://graphite.sil.org/ (repository: https://github.com/silnrsi/graphite)
- Releases: https://github.com/silnrsi/graphite/releases
- Sources:
  - The project's GitHub release asset.
  - fontTools 4.68.0 from PyPI, for the comparator tests only.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/graphite2.html#graphite2

## Build

The `sed`s are the book's fixes for CMake 4 and GCC 15: drop the
`CMP0012` policy line, use `FindPython3`, raise
`cmake_minimum_required` to 4.0.0, and add `<cstdint>` to a test.
`FindPython3` names its variables differently from the old
`PythonInterp`, so a short Python edit maps them back
(`PYTHON_EXECUTABLE` and friends) and replaces the removed
`EXEC_PROGRAM` with `execute_process`, leaving the ctypes tests
unchanged.

The recipe publishes `library/graphite2` (the library, headers and CMake
files) and `apps/graphite2` (`gr2fonttest`).

## Tests

`ctest` runs the upstream suite except `nametabletest`, which the book
expects to fail.

The comparator tests need fontTools and set `PYTHONPATH` to the tree's
`python/` directory, so the script pip-installs fontTools there
(`--target`); it never reaches the package. canopa-linux used a
virtualenv under `/home/builder`, which is read-only here.

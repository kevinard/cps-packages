# library/python-cython

- Upstream: https://cython.org/ (https://github.com/cython/cython)
- Releases: https://github.com/cython/cython/releases
- Source: the GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/python-modules.html#cython

## Tests

Upstream's full `runtests.py` suite runs, as the book does, with every
default category and no exclusions. `-j2` splits it into two shards to
bound resource use. It takes a long time.

## Workarounds

The book tests the installed package, and the build root is read-only, so
the script puts the staged payload first on `PYTHONPATH` and `PATH`
instead of copying `$DESTDIR` into the root.

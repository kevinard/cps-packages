# library/boost

- Upstream: https://www.boost.org/ (repository: https://github.com/boostorg/boost)
- Releases: https://github.com/boostorg/boost/releases
- Source: the `b2-nodocs` release asset on GitHub, the tarball the book
  uses.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/boost.html#boost

## Build

canopa-linux's script sourced a helper that existed only in its VM and
pinned no source, so the recipe was rewritten from the book's steps with
the tarball pinned. It builds shared, multithreaded libraries with
Python support. The book's i386-only transform does not apply to x86_64.

Boost links ICU, so it needs a rebuild when ICU's soname changes; the
move to ICU 79 is one such change (`docs/blfs-migration.md`).

## Tests

Boost.Build's own suite runs (`tools/build/test/test_all.py
--not-parallel`). canopa-linux also passed `--slow`; the rewrite drops
it, and the reason is not recorded. Boost's library test suites do not
run.

# devel/nasm

- Upstream: https://www.nasm.us/
- Releases: https://www.nasm.us/pub/nasm/releasebuilds/
- Source: NASM's release directory.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/nasm.html#nasm

## Build

The optional prebuilt documentation tarball is not used.

## Tests

`make travis` runs upstream's CI suite, `travis/nasm-t.py`, which
assembles each `travis/test/*.json` case and compares the output with
the checked-in expected files; it needs `devel/python`. The make rule
ignores the runner's exit status and fails only on `FAIL` lines, so the
script also checks that `travis.log` has passing tests, which catches a
missing Python. 301 tests pass; `time.json` is disabled upstream (its
output depends on the build time).

`make test` (`test/performtest.pl`) is not run: it compares against
golden files that an earlier `make golden` run must create, so in a
fresh tree it checks nothing. The book says NASM has no test suite.

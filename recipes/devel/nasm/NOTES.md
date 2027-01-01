# devel/nasm

- Upstream: https://www.nasm.us/
- Releases: https://www.nasm.us/pub/nasm/releasebuilds/
- Source: NASM's release directory.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/nasm.html#nasm

In this repository for `system/edk2-cloudhv`. cps-packages-desktop has a
recipe of its own, from before.

Revisions start at 4: this publisher published 3.02-1 to 3.02-3 before the
desktop split and withdrew them, so those IDs are taken.

## Tests

`make travis` runs upstream's CI suite, `travis/nasm-t.py`, which compares
the output of each case with the checked-in one and needs `devel/python`.
Its make rule ignores the runner's exit status and fails only on `FAIL`
lines, so the script also checks that some tests passed, which catches a
missing Python.

`make test` is not run: it compares against golden files that an earlier
`make golden` must create, so in a fresh tree it checks nothing.

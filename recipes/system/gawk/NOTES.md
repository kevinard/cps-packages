# system/gawk

- Upstream: https://www.gnu.org/software/gawk/
- Releases: https://ftp.gnu.org/gnu/gawk/
- Source: ftp.gnu.org.
- Book: LFS 13.1-systemd, section 8.31 (Gawk)

## Patches

- `0001-offline-test-selection.patch`: drops `nonfatal3` from the test
  list in `test/Makefile.in`. The test resolves localhost and opens an
  Internet socket, and the sandbox allows only Unix sockets. Production
  networking code is unchanged. Local, not submitted upstream.

## Build

Gawk is part of the compiler loop (`build/base`'s runtime closure), so it
requests `build/base` with `bootstrap=#true`; see `docs/bootstrap.md`.
The `sed` that skips the `extras` directory, the removal of the versioned
`gawk-5.4.1` link, the `awk.1` manual page link and the extra docs follow
the book.

## Tests

`make check` runs the upstream suite except `nonfatal3`, with
`PAGER=cat`. `test/Makefile` calls `egrep` to detect `-M` in
`GAWK_TEST_ARGS`; `build/minimal` ships the wrapper. Where it is missing
(the seed's `build/base` in stage 1), the check fails and the suite takes
the non-MPFR branch, which is the one it needs anyway.

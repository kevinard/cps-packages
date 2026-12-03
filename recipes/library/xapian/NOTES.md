# library/xapian

- Upstream: https://xapian.org/
- Releases: https://xapian.org/download
- Source: oligarchy.co.uk, Xapian's download host (the links on
  xapian.org point there).
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/xapian.html#xapian

The recipe builds xapian-core and publishes `library/xapian` (libxapian,
headers and docs) and `apps/xapian` (the command-line tools).

## Tests

`make check` runs the upstream suite, and its 3441 tests pass.
`qp_scale1` is skipped: it times query parsing at two sizes and compares the
timings, so it fails when the machine is loaded. Xapian has no switch for
timing-sensitive tests, so a `sed` adds `SKIP_TEST("timing-sensitive")`
to it in `tests/api_queryparser.cc`.

## Workarounds

The remote TCP backend tests run `xapian-tcpsrv` on 127.0.0.1, so the
sandbox allows `socket:inet`.

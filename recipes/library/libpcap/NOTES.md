# library/libpcap

- Upstream: https://www.tcpdump.org/
- Releases: https://www.tcpdump.org/release/
- Source: tcpdump.org's release directory.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/basicnet/libpcap.html

Version 1.11.1 comes from the BLFS development book (see
docs/blfs-migration.md); canopa-linux built 1.10.6.

## Build

The build needs `devel/flex` and `devel/bison` for the filter grammar.
As the book does, the script comments out the install of the static
library in the `Makefile`.

## Tests

`make check` builds `testprogs/` and runs `testprogs/TESTrun` (filter
compilation and savefile checks, needs `devel/perl`) and
`opendeadtest`. The book says the package has no test suite. The
toolchain requests `system/iana-etc`: about 900 filter tests resolve
service and protocol names such as `smtp` and `tcp` through
`/etc/services` and `/etc/protocols`.

About 16,000 tests pass and about 6,600 are skipped by `TESTrun`'s own
conditions:

- About 5,400 need test entries in `/etc/hosts`, `/etc/networks` or
  `/etc/ethers`. The paths are fixed and the build root is read-only,
  so they cannot be provided.
- About 120 cover remote capture (`ENABLE_REMOTE`), which the build
  does not enable.
- The rest are for other operating systems or big-endian hosts.

The script runs `$CPS_BUILD_JOBS` test jobs (the default is one) and
raises the limit of one second per test to 60 with `TEST_TIMEOUT`: the
limit only catches hangs, and one second flakes on a loaded build host.

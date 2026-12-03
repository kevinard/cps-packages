# library/umockdev

- Upstream: https://github.com/martinpitt/umockdev
- Releases: https://github.com/martinpitt/umockdev/releases
- Source: the `umockdev-0.20.0.tar.xz` asset of the GitHub release.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/umockdev.html#umockdev.
  The version follows the BLFS development book (r13.1-712); see
  `docs/blfs-migration.md`.

The recipe publishes `library/umockdev` (the libraries, preload library,
headers, GIR and Vala API files) and `devel/umockdev` (the
`umockdev-*` tools).

Both are `LGPL-2.1-or-later`, per `COPYING`, the README and the source
headers. The one BSD-3-Clause file, `src/pcap-usb-1.11.h`, is only
compiled against libpcap older than 1.11.

`library/libgudev` requests this package with `bootstrap=#true` for its
tests, since this recipe builds against libgudev.

## Tests

`ninja test` runs all seven suites, except two checks in
`tests/test-umockdev-vala.vala` that need a real sysfs (see Workarounds).
The book runs the tests as root; here they run as `builder`.

## Workarounds

The sandbox's `/sys` is an empty directory, not sysfs. Two checks in the
Vala suite depend on the real one:

- The relative-path part of `fs_ops` runs when `/sys` exists. A `sed`
  makes it test for `/sys/devices` instead, so that part skips in the
  sandbox.
- `detects_running_outside_testbed` assumes a real system whenever
  `/sys` is inode 1, as a real sysfs is. It cannot pass in the sandbox,
  so a `sed` deletes it.

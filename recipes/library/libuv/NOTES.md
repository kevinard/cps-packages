# library/libuv

- Upstream: https://libuv.org/ and https://github.com/libuv/libuv
- Releases: https://dist.libuv.org/dist/
- Source: libuv's release server.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libuv.html

Version 1.53.0 comes from the BLFS development book (see
docs/blfs-migration.md); canopa-linux built 1.52.1.

## Build

The source tarball has no `configure`; as the book does, the script runs
`autogen.sh` (hence `build/autotools`). The optional Sphinx man page is
not built.

## Tests

The script builds `test/run-tests` and runs each upstream test on its
own, counting a skipped test (exit status 7) as a pass. Five tests are
left out:

- `fs_chown`, `fs_chown_iouring`, `spawn_setgid_fails` and
  `spawn_setuid_fails`: the sandbox maps only the builder's ID, so
  changing a file or process to another ID fails with `EINVAL` where the
  tests expect `EPERM`.
- `timer_run_once`: it expects a 1 ms timer to fire within one loop
  iteration, which a loaded worker can miss.

## Workarounds

The tests serve and connect on loopback, so the recipe allows
`socket:inet`, `socket:inet6` and `socket:netlink-route`.

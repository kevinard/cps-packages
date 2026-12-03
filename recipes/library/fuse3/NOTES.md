# library/fuse3

- Upstream: https://github.com/libfuse/libfuse
- Releases: https://github.com/libfuse/libfuse/releases
- Source: the project's GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/fuse.html#fuse3

## Build

As the book does, a `sed` comments out the udev rules install in
`util/meson.build`; the base system's systemd and udev provide FUSE
support. The book's `/etc/fuse.conf` is written with every option
commented out.

The recipe publishes `library/fuse3` (the library, headers and docs) and
`system/fuse3` (`fusermount3`, `mount.fuse3`, man pages and
`/etc/fuse.conf`). `fusermount3` is setuid root through the manifest's
`file` action (mode 4755).

## Tests

`meson test` runs upstream's shell-case runner (`test/run-tests.py`),
with its run directory under `/build`. The sandbox has no `/dev/fuse`,
so 86 of the 87 cases skip themselves; only `unit/test_abi` runs.

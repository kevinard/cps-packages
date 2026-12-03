# library/btrfs-progs

- Upstream: https://btrfs.readthedocs.io/ (repository: https://github.com/kdave/btrfs-progs)
- Releases: https://www.kernel.org/pub/linux/kernel/people/kdave/btrfs-progs/
- Source: the maintainer's kernel.org directory.

The header names no book page; the script follows BLFS's btrfs-progs
instructions and cites the development book (r13.1-712) for its test
exclusions.

## Build

The recipe publishes `library/btrfs-progs` (`libbtrfs`, `libbtrfsutil`,
headers and section 5 man pages) and `system/btrfs-progs` (the tools and
section 8 man pages).

As BLFS recommends, the documentation is not rebuilt
(`--disable-documentation`); the man pages shipped in `Documentation/`
are installed. The toolchain requests `library/python-setuptools`, which
the build needs.

## Tests

The `fsck`, `mkfs`, `cli`, `convert`, `misc` and `fuzz` suites run, each
even if another fails. Four tests that the development book documents as
known failures are deleted first: `fsck-tests/074-raid56-read`,
`mkfs-tests/042-rootdir-contents`,
`misc-tests/041-subvolume-delete-during-send` and
`fuzz-tests/010-simple-sb`.

Most cases need root, loop devices and a Btrfs-capable kernel, so they
report NOTRUN as `builder`. The suites check for `udevadm`, `getfacl` and
`file` before reaching that root check and fail without them, so the
toolchain requests `system/systemd`, `system/acl-tools` and `system/file`.

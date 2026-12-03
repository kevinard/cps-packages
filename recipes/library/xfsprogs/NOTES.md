# library/xfsprogs

- Upstream: https://git.kernel.org/pub/scm/fs/xfs/xfsprogs-dev.git
- Releases: https://www.kernel.org/pub/linux/utils/fs/xfs/xfsprogs/
- Source: kernel.org's xfsprogs directory.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/xfsprogs.html#xfsprogs

The recipe publishes `library/xfsprogs` (libhandle, the headers, udev
rules, translations and section 2, 3 and 5 manual pages) and
`system/xfsprogs` (the `mkfs.xfs`, `xfs_*` tools, systemd units, the
tmpfiles.d file and section 8 pages).

## Build

The `make` variables and `install-dev` follow the book, and the static
`libhandle.a` is removed. `configure` found neither the systemd unit nor
the udev rule directory in the build root, so the script passes
`--with-systemd-unit-dir` and `--with-udev-rule-dir` explicitly and the
package ships both.

`make install` creates an empty `/var/lib/xfsprogs`, which no package may
ship. The script removes it and writes
`/usr/lib/tmpfiles.d/xfsprogs.conf`, declared with `tmpfiles` in the
`system/xfsprogs` manifest, to create it. canopa-linux
ran `systemd-tmpfiles --create` at build time, which belongs to install
time; that call is gone.

## Tests

None run: the book prescribes no upstream test target. canopa-linux
checked the installed tools by hand; those checks are not part of this
recipe.

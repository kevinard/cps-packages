# apps/rsync

- Upstream: https://rsync.samba.org/
- Releases: https://download.samba.org/pub/rsync/src/, also published at
  https://github.com/RsyncProject/rsync/releases
- Source: upstream's download server.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/rsync

Release tarballs are signed by Zen Dodd
(`C0E1054505704F757D925AB26A64E8AA2EFBCF5D`), one of the three keys Arch
accepts. The signature of 3.5.3 was checked when the recipe was written. The
server sends it compressed with gzip: use `curl --compressed`.

## Build

popt and zlib come from the tree instead of the copies in the tarball. The
manual pages are the ones in the tarball, as `python-commonmark`, which
regenerates them, is not packaged.

Not shipped, because nothing here needs them yet:

- `rrsync`, which restricts an SSH key to a directory. It is a Python script.
- The daemon's units and `/etc/rsyncd.conf`. Copying over SSH needs neither,
  and `make install` installs neither.

`rsync-ssl` runs `openssl`, from `system/openssl`, only to reach a daemon over
TLS, so the package does not require it.

## Tests

`make check` runs the default protocol's suite. The daemon tests connect over
loopback, so the recipe allows Internet sockets. Git and the ACL and attribute
tools are in the toolchain because tests run them.

The sandbox maps one user and one group. `chown` and `setfacl` with any other
ID fail with "Invalid argument", so the seven tests that need one are skipped:
`acls-default`, `backup-deleted-directory-attributes`, `chgrp`,
`daemon-groupmap-wild`, `directory-setgid`, `ownership-depth` and
`protected-regular`. About 50 more report themselves as unsupported, most of
them because they need root.

# library/keyutils

- Upstream: https://git.kernel.org/pub/scm/linux/kernel/git/dhowells/keyutils.git/
- Releases: https://git.kernel.org/pub/scm/linux/kernel/git/dhowells/keyutils.git/refs/tags
- Source: git.kernel.org's snapshot of the `v1.6.3` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/keyutils.html

## Build

`make install` takes the book's `NO_ARLIB=1` (no static library) and
`/usr` directories. The recipe publishes `library/keyutils` (the library,
headers, `usr/share/keyutils`, man sections 3, 5 and 7) and
`system/keyutils` (the commands, man sections 1 and 8, and the
`/etc/request-key.conf` configuration, preserved on upgrade).

## Tests

`make test` runs the upstream suite after installation, with the
installed `keyctl` and library on `PATH` and `LD_LIBRARY_PATH`. The
recipe allows the `add_key`, `keyctl` and `request_key` syscalls in its
sandbox. `SKIPROOTREQ=yes` and `SKIPINSTALLREQ=yes` skip the checks that
need root or an installed `request-key` with its `/etc/request-key.conf`.

The script adjusts `tests/toolbox.inc.sh`: it hardcodes little-endian
instead of asking `file(1)`, which the tree does not package, and it reads
the build user's key quota from `/proc/key-users` instead of root's. It
removes four tests the sandbox cannot pass:

- `keyctl/permitting/valid` and `keyctl/permitting/bad-args`: they chown
  and chgrp keys to UIDs 0 and 1, which are not mapped in the build's user
  namespace, so the kernel returns `EINVAL` instead of `EACCES` or
  `ENOKEY`.
- `features/limits`: it creates keys up to the maximum description size,
  which runs into the non-root key quota (`EDQUOT`).
- `features/builtin_trusted`: the kernel's `.builtin_trusted_keys`
  keyring is not reachable from the build.

The book's `sed` that rewrites `$$` in `tests/toolbox.inc.sh` is gone; the
endianness check it touched no longer runs.

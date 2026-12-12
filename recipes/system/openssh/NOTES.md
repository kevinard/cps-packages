# system/openssh

- Upstream: https://www.openssh.com/
- Releases: https://ftp.openbsd.org/pub/OpenBSD/OpenSSH/portable/
- Source: OpenBSD's portable OpenSSH directory, from `cdn.openbsd.org`
  first (byte-identical) because `ftp.openbsd.org` failed its TLS
  handshake with curl.
- Source: BLFS's systemd units tarball (`blfs-systemd-units-20251204`)
  from linuxfromscratch.org, for `sshd.service` and its socket-activated
  variant.
- Book: BLFS 13.1-systemd, chapter 4 (OpenSSH). The header names no
  page. The version is the fixed release for LFS advisories sa-13.1-057
  and sa-13.1-107.

## Build

- The book's account and directory setup runs at install time instead:
  `/usr/lib/sysusers.d/openssh.conf` creates the `sys` group (GID 2) and
  the `sshd` privilege separation account (UID and GID 50, as BLFS
  assigns them), and `/usr/lib/tmpfiles.d/openssh.conf` creates
  `/var/lib/sshd`. The manifest declares both and makes `ssh-keysign`
  setuid.
- `make install-nokeys` keeps host keys out of the package. A `sed` adds
  `ExecStartPre=/usr/bin/ssh-keygen -A` to the BLFS units, so each
  machine generates its missing keys when the service first starts.
- `sshd_config` gets `PermitRootLogin no`, as the book recommends, and
  also turns off password and keyboard-interactive login, so only key
  login works. That policy came with the canopa-linux import. Open
  question (2026-12-03): a remote install needs a way to put the first
  key in place, or a first-boot password login, before this policy
  works for it. Kept as is until the installer settles that.
- `ssh-copy-id` and its manual page are installed from `contrib`.
  Revision 10.6p2-3 fixed the manual page install: 10.6p2-2 shipped a
  regular file at `usr/share/man/man1`, which conflicted with other
  packages' manual page directories and broke solving any toolchain with
  `devel/git`.

## Tests

`make -j1 tests` runs the regression suite serially: its targets share
key files. sshd runs unprivileged, so the tests need neither the account
nor the privilege separation directory.

## Workarounds

The tests serve and connect on loopback, so the sandbox allows
`socket:inet` and `socket:inet6`.

## Services

The manifest declares `preset` for sshd.service, so CPS applies the
distribution's preset policy when the package is installed. The policy
is default-off (`system/systemd`'s `99-default.preset`); the role and
hardware packages (`system/canopa-*`) enable units.

# system/iproute2

- Upstream: https://wiki.linuxfoundation.org/networking/iproute2 and
  https://git.kernel.org/pub/scm/network/iproute2/iproute2.git
- Releases: https://www.kernel.org/pub/linux/utils/net/iproute2/
- Source: kernel.org's iproute2 directory, through cdn.kernel.org.
- Book: LFS 13.1-systemd, section 8.67 (IPRoute2). The version follows
  the LFS development book (r13.1-42-systemd); see
  `docs/lfs-migration.md`.

## Build

As the book does, `arpd` and its manual page are left out (it needs
Berkeley DB). `NETNS_RUN_DIR=/run/netns` sets the network namespace
directory, and `SBINDIR=/usr/sbin` installs the programs where the
merged-`/usr` step moves them into `/usr/bin`.

## Tests

No upstream suite runs. The script checks that the new `ip`, `tc` and
`ss` print their versions.

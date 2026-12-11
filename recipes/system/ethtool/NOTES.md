# system/ethtool

- Upstream: https://www.kernel.org/pub/software/network/ethtool/ (repository: https://git.kernel.org/pub/scm/network/ethtool/ethtool.git)
- Releases: https://www.kernel.org/pub/software/network/ethtool/
- Source: the kernel.org release directory (`configure` generated).
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/ethtool

## Build

Configured as Arch does, with netlink support through libmnl.

## Tests

`make check` runs `test-cmdline`, the only test of a netlink build
(`test-features` is built only without netlink). It parses command lines
against faked ioctls, but still opens the `AF_INET` datagram control
socket first and exits 70 without it, so the recipe allows `socket:inet`.

Skipped: the eight `IS_NL` rows of `test-cmdline.c`, deleted by `sed`.
Their expected result depends on ethtool reaching the kernel's generic
netlink family; the sandbox refuses `NETLINK_GENERIC` sockets (only
`socket:netlink-route` can be allowed), so ethtool falls back to ioctls
and the results flip.

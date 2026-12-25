# system/nftables

- Upstream: https://www.netfilter.org/projects/nftables/
- Releases: https://www.netfilter.org/projects/nftables/files/
- Source: the netfilter project's release directory (man pages prebuilt).
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/nftables

## Build

Configured as Arch does (JSON support, readline CLI, example rulesets in
`/usr/share/nftables`), without the Python bindings, which nothing uses.
`libnftables` ships in this package: only nft itself and the Python
bindings use it.

`nftables.service` loads `/etc/nftables.conf`. Unlike Arch, no default
`/etc/nftables.conf` is shipped: a firewall policy is the image's choice,
and the unit does nothing until the file exists
(`ConditionPathExists`). `/usr/share/nftables/*.nft` and
`/usr/share/doc/nftables/examples` hold starting points. The unit also
flushes the ruleset on stop, and so on restart, and reloads it on
`systemctl reload`. The flush removes every program's tables, Docker's
included: the unit cannot know which ones `/etc/nftables.conf` made. A role
that knows overrides `ExecStop=`, as `system/canopa-server-hardened` does
(#78). The
manifest declares `preset "nftables.service"`, so a role that enables it
(`system/canopa-server-hardened`) takes effect when the package is
installed, not only at first boot.

## Tests

Not run. Every suite (`tests/shell`, `tests/py`, `tests/monitor`,
`tests/json_echo`) talks to the kernel over netfilter netlink, and the build
sandbox's seccomp policy denies netlink sockets other than route netlink,
with no allowance to lift that. `tests/build` only rebuilds the tree with
every configure combination.

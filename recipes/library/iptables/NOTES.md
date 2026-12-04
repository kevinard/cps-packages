# library/iptables

- Upstream: https://www.netfilter.org/projects/iptables/
- Releases: https://www.netfilter.org/projects/iptables/files/
- Source: netfilter.org's release directory.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/iptables.html#iptables

## Build

Configured as the book does: the legacy (non-nftables) backend
(`--disable-nftables`) with `libipq`. The recipe publishes
`library/iptables` (the libraries, headers, xtables data and section 3
man page) and `system/iptables` (the tools and their man pages).

## Tests

Not run, because the build sandbox cannot provide what the suite
needs. Upstream's `make check` runs `xlate-test.py`, `iptables-test.py`
and `iptables/tests/shell/run-tests.sh`; all of them need root, and the
shell tests run each case under `unshare -n`.

Root in a private network namespace is available: with
`sandbox { allow "user-namespaces" }`, `unshare -rn` gives the build UID
0 and its own network namespace (tried on 2026-12-03). The tests still
fail there, because:

- This build is the legacy backend (`--disable-nftables`). Legacy
  iptables needs the kernel's `ip_tables`, `iptable_filter` and
  `ip6_tables` tables, which a new network namespace gets only when the
  modules are loaded on the host. They were not, and a user namespace
  cannot load modules: every command failed with "Table does not exist
  (do you need to insmod?)". Whether the suite passes would depend on the
  build host's loaded modules.
- The nftables backend, and `xlate-test.py`, which needs it, talk to the
  kernel over `NETLINK_NETFILTER` sockets. The sandbox allows only route
  netlink sockets (`socket:netlink-route`), so enabling that backend
  would not help either.
- `iptables-test.py` creates namespaces with `ip netns` (iproute2) and
  `0008-unprivileged_0` switches users with `runuser`; both would also
  need adding to the toolchain.

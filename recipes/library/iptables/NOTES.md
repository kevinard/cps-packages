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

Not run yet. Upstream's `make check` runs `iptables-test.py`,
`xlate-test.py` and `iptables/tests/shell/run-tests.sh`, which need root
and `unshare -n`. The book prescribes no test target.

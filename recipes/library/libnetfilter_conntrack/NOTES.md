# library/libnetfilter_conntrack

- Upstream: https://www.netfilter.org/projects/libnetfilter_conntrack/
- Releases: https://www.netfilter.org/projects/libnetfilter_conntrack/files/
- Source: the netfilter project's release directory.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libnetfilter_conntrack

## Build

Plain `./configure --prefix=/usr --disable-static`, as Arch.

## Tests

`make check` builds the programs in `qa/`; the ones that run need a live conntrack table and are not run by it.

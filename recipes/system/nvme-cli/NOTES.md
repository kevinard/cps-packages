# system/nvme-cli

- Upstream: https://github.com/linux-nvme/nvme-cli
- Releases: https://github.com/linux-nvme/nvme-cli/releases
- Source: GitHub's archive of the `v3.3` tag.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/nvme-cli

## Build

nvme-cli 3 carries libnvme in its tree and builds it as libnvme3
(`libnvme3.so`, headers under `libnvme3/`, `libnvme3.pc`), as Arch does.
It installs beside libnvme 1 (`library/libnvme`), which libblockdev and
NetworkManager still link. Nothing else links libnvme3, so it stays in
this package, with its headers as the `devel` facet.

Arch's options: man pages from the prebuilt sources, KMIP off, units
in `/usr/lib/systemd/system`, udev rules in `/usr/lib/udev/rules.d`.
Every auto feature Arch's build environment satisfies has its library in
the toolchain: json-c, OpenSSL, keyutils, libkmod, libarchive and
libsystemd. libsystemd 262 enables `nvme-discoverd` (NVMe-oF discovery
daemon, with mDNS), which replaces the legacy autoconnect units and
rules. `-D python=disabled` drops the libnvme3 bindings, which need SWIG.
`devel/python` generates the shell completions and runs the tests.

The `/etc/nvme/*.sample` files go to `/usr/share/doc/nvme-cli`: nvme reads
no file there until the administrator writes one. Arch's install script
also writes `/etc/nvme/hostnqn` and `hostid`; CPS runs no scripts, and
nvme falls back to an NQN derived from the machine's DMI UUID.

## Services

`nvme-discoverd.service` declares `preset`.

## Tests

`meson test` runs the unit and mock tests (Arch runs none). The recipe
lifts `socket:netlink-route` for `net-util`, which looks up the egress
interface of loopback, and `socket:inet` for the `fabrics` mock tests,
whose ethtool ioctl goes through an AF_INET socket before the mock
answers it. The screen tests of `nvme top` (`TestTop` in
`tests/cli/nvme_top_test.py`) are skipped: `top` opens a uevent netlink
socket, which the sandbox does not have. Its JSON tests run.

# system/qemu-guest-agent

- Upstream: https://www.qemu.org/
- Releases: https://download.qemu.org/
- Source: QEMU's release server.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/qemu
  (the `qemu-guest-agent` split package)

The QEMU guest agent, `qemu-ga`: lets a QEMU or KVM host query the guest
(interfaces, filesystems, OS info), freeze filesystems for snapshots,
shut it down cleanly and set the time.

## Patches

- `0001-meson-libudev-for-guest-agent-only-builds.patch`: `meson.build`
  looks up libudev only when system emulators or tools are built, so a
  guest-agent-only build silently dropped it (`--enable-libudev` too). The
  patch adds the guest agent to that condition, and the script checks
  that `qemu-ga` links libudev. Written for this tree; not upstream.

## Build

Arch builds all of QEMU and picks `qemu-ga` out of it. This recipe builds
the agent alone: `--without-default-features --disable-system
--disable-user --disable-tools --enable-guest-agent --enable-libudev`, so
the 140 MB tarball yields one binary in a few minutes. libudev is the
feature that matters to the agent (disk and filesystem details for
`guest-get-disks` and `guest-get-fsinfo`); Arch's agent also links
liburing and libnuma only because its whole QEMU build does.

configure creates a Python venv and installs QEMU's bundled Meson and
`qemu.qmp` wheels into it. `--disable-download` keeps it off PyPI, and
the toolchain provides pip, setuptools and wheel for the local installs.

No `qemu-ga.8`: QEMU's manual pages need Sphinx, which is not packaged.

## Files

- `qemu-guest-agent.service` is upstream's (`contrib/systemd`), and
  `99-qemu-guest-agent.rules` is Arch's: udev starts the service when the
  `org.qemu.guest_agent.0` virtio port appears. The unit has an empty
  `[Install]` section, so there is no `preset`: nothing needs enabling.
- Arch ships `/etc/qemu/qemu-ga.conf` and the freeze hook in `/etc/qemu`.
  Here nothing goes to `/etc`: the agent's defaults already match Arch's
  configuration except for the hook, so the unit passes
  `--fsfreeze-hook=/usr/lib/qemu/fsfreeze-hook` instead. The hook is
  upstream's script, changed only to run the administrator's scripts from
  `/etc/qemu/fsfreeze-hook.d`, as it does in Arch. Upstream's sample
  script is in `/usr/share/doc/qemu-guest-agent/fsfreeze-hook.d`.

## Tests

`make check` runs what this configuration builds: the unit tests
(including `test-qga`, which runs the agent against itself), the QAPI
schema, decodetree and tracetool suites. `test-qga` lists the network
interfaces with `getifaddrs()` and interface ioctls on an IP socket, so
the recipe allows route netlink and loopback IPv4 and IPv6 sockets.

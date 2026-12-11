# library/libv4l

- Upstream: https://git.linuxtv.org/v4l-utils.git
- Releases: https://linuxtv.org/downloads/v4l-utils/
- Source: LinuxTV's release directory.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/v4l-utils

## Build

One v4l-utils build, two packages: `library/libv4l` (the libraries, the
`v4l1compat`/`v4l2convert` and `v4l2-tracer` preload libraries and
plugins under `/usr/lib/libv4l`, headers) and `apps/v4l-utils` (the
tools, the ir-keytable udev rule and keymaps, man pages). The udevd
drop-in that lets ir-keytable load BPF decoders is installed only with
`bpf`. Like Arch,
the gconv modules are disabled. Also disabled:

- `bpf`: IR BPF protocol decoders need libbpf and clang's BPF target;
  libbpf is not in the tree.
- `qv4l2`, `qvidcap`: Qt test GUIs.
- Doxygen documentation.

`v4l2-dbg` hardcodes `sbin` as its install directory; the script points
it at `bin`, as Arch does. `/etc/rc_maps.cfg` stays in `/etc` (preserved
configuration): ir-keytable's udev rule reads only that path.

## Tests

Upstream has no test suite.

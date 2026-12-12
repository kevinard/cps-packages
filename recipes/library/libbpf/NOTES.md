# library/libbpf

- Upstream: https://github.com/libbpf/libbpf (the kernel's `tools/lib/bpf`,
  mirrored and released on its own)
- Releases: https://github.com/libbpf/libbpf/releases
- Source: GitHub's archive of the release tag.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libbpf

## Build

As Arch: `make -C src`, installed to `/usr/lib`. The static archive is
removed, as the tree ships shared libraries only. `system/systemd`'s BPF
framework and `devel/bpftool` use it.

## Tests

None: libbpf's tests are the kernel's BPF selftests, which need a running
kernel with BPF.

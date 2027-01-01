# system/cloud-hypervisor

- Upstream: https://github.com/cloud-hypervisor/cloud-hypervisor
- Releases: https://github.com/cloud-hypervisor/cloud-hypervisor/releases
- Source: the GitHub release's `cloud-hypervisor-v55.0.tar.xz`, which
  upstream makes with the vendored crates in it, so the recipe has no
  `sources.sh`.

The VMM of canopa zones' `vm` brand (#119).

## Build

- The binaries are static, so zones' VMM image holds them and the firmware
  without a C library. Upstream's static release links musl, which this
  tree does not have. Here they link glibc's `libc.a`, with
  `-C target-feature=+crt-static`. `--target` names the host's own target
  because without it Cargo passes the flag to proc macros too, which are
  shared libraries.
- A static glibc loads its name service modules at run time, so on a system
  without this glibc a host name does not resolve where the VMM takes an
  address (migration over TCP). IP addresses work.
- `-fno-lto` for C: the only C code is the zstd that `zstd-sys` bundles,
  and rustc links it without GCC's LTO plugin.
- Default features: KVM and io_uring. Upstream's release adds `mshv`, for
  Microsoft Hypervisor hosts.
- The package ships `cloud-hypervisor` and `ch-remote`, as upstream's
  release does, and not the vhost-user backends.
- Neither binary has file capabilities. Creating a TAP device takes
  `CAP_NET_ADMIN`; the caller can pass an open one instead (`--net fd=`).

For a guest's firmware, see `system/edk2-cloudhv`.

## Tests

The unit tests of the whole workspace. The recipe lifts the sandbox's
limits on io_uring and IPv4 sockets for them. Skipped:

- 25 tests in `hypervisor`, `pci` and `vmm` that create a virtual machine:
  the sandbox has no `/dev/kvm`.
- `prefault::tests::test_numa_node_cpu_set`, which reads `/sys`.
- The 20 tests of `formats::vhdx::dynamic` and `formats::vhdx::engine_sync`
  that create their images with `qemu-img`; QEMU is not packaged (#67).

Upstream's integration tests boot guests and do not run. After an update,
boot a disk image with the new binary and `system/edk2-cloudhv`.

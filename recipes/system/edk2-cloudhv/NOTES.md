# system/edk2-cloudhv

- Upstream: https://github.com/tianocore/edk2
- Releases: https://github.com/tianocore/edk2/releases
- Source: GitHub's archives of the release tag and of the two submodules
  the platform needs, at the commits the tag names
  (`git ls-tree edk2-stable202611 PATH`). GitHub's archives leave
  submodules out.

`/usr/share/edk2/x64/CLOUDHV.fd` is the UEFI firmware that
`cloud-hypervisor --firmware` boots a disk image with. The directory is the
one Arch's `edk2-ovmf` uses. OVMF for QEMU is another platform of the same
source and is not built (#67).

## Why EDK2

Cloud Hypervisor supports two firmwares. rust-hypervisor-firmware is much
smaller, but its latest release, 0.5.0 from 2024, boots neither disk tried
on 2027-01-01: Debian 13's shim stops with "import_mok_state() failed", and
on a Canopa disk it does not find the boot loader. It also needs a nightly
Rust. EDK2 boots both.

Cloud Hypervisor keeps a fork of EDK2, but its changes are for AArch64;
its `docs/uefi.md` builds the x86-64 firmware from upstream.

## Build

- `NETWORK_ENABLE=FALSE`: guests boot from disks. This also keeps OpenSSL,
  which iSCSI boot uses, out of the firmware and the sources.
- `BUILD_SHELL=FALSE`: `CloudHvX64.dsc` says not to enable the shell in
  production.
- Secure Boot is off, upstream's default. Cloud Hypervisor maps the
  firmware read-only, so a guest could not keep enrolled keys.
- The distribution's compiler flags are unset: EDK2 sets its own for
  freestanding code.
- `SecurityPkg.dec` lists libspdm's include directory, which the build
  requires to exist. Nothing in this platform includes from it, so an empty
  directory stands in for the submodule.

On an update, compare the submodule commits and the `mkdir` above with the
new tag.

## Tests

None run in the build, as the sandbox has no KVM.

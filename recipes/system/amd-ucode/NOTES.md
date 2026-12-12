# system/amd-ucode

- Upstream: https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git
- Releases: https://cdn.kernel.org/pub/linux/kernel/firmware/
- Source: kernel.org's linux-firmware release tarballs, which carry AMD's
  microcode in `amd-ucode/`.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/linux-firmware
  (the `amd-ucode` package)

## Build

Installs `amd-ucode/*.bin` uncompressed in `/usr/lib/firmware/amd-ucode`,
as `system/intel-ucode` does for Intel. `WHENCE` lists them as `RawFile`,
so `make install-zst` would not compress them either. The `README` and
the `.asc` signatures are left out; `system/linux-firmware-other` drops
its copy of the directory. Arch also builds an early cpio
(`/boot/amd-ucode.img`); here the initramfs generator assembles it.

`system/dracut` (112) with `early_microcode="yes"` and `hostonly="no"`
(its `50-canopa.conf`) concatenates every file in
`/lib/firmware/amd-ucode` except `README*` and `*.asc` into
`kernel/x86/microcode/AuthenticAMD.bin` of the early cpio (the
`early_microcode` block of `dracut.sh`). It reads the files as they are,
so they must not be compressed. The kernel's late loader reads the same
files by name (`amd-ucode/microcode_amd_fam19h.bin`).

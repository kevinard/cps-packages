# system/kernel

- Upstream: https://www.kernel.org/
- Releases: https://www.kernel.org/ (the 6.12 long-term series) and
  https://cdn.kernel.org/pub/linux/kernel/v6.x/
- Source: kernel.org, through cdn.kernel.org.
- Book: none followed. The LFS inventory maps LFS 13.1-systemd section
  10.3 (Linux) to this recipe; the configuration is the tree's own.

The tree keeps the 6.12 long-term series rather than the book's kernel,
at 6.12.119 since the move to the development books; `devel/linux-headers`
follows the same series (`docs/lfs-migration.md`).

## Build

The configuration is `distro.config` plus `canopa.config`, merged with
`merge_config.sh` and `make olddefconfig`; the build fails if any line of
`canopa.config` did not survive. `distro.config` is Arch Linux's
`linux-lts` configuration for 6.12.75, copied unchanged from
https://gitlab.archlinux.org/archlinux/packaging/packages/linux-lts/-/raw/6.12.75-1/config
(Arch's last 6.12 release; it moved `linux-lts` to 6.18). It builds every
driver as a module, so the kernel runs on real laptops and desktops (the
reference machine is a Dell XPS 9315: i915/xe, iwlwifi, SOF SoundWire
audio, IPU6 camera, Thunderbolt), not only in VMs. To refresh it, take the
newest Arch `linux-lts` config of the series and let `olddefconfig` fill in
symbols added since. `canopa.config` explains its settings: root on
Btrfs booted by systemd-boot from a VFAT ESP, with NVMe, SATA, virtio,
Btrfs and VFAT built in so a VM boots without an initramfs; cgroups,
namespaces, seccomp and the other features systemd, Bubblewrap and CPS
need; zstd-compressed modules and firmware; BTF type information for
the kernel and modules (`devel/pahole` encodes it from DWARF5), which
BPF CO-RE programs and sched_ext need. The DWARF is zstd-compressed,
as uncompressed it does not fit in the build's 20 GiB `/build`; none of
it is shipped. Encrypted roots boot through the initramfs that
`system/dracut`'s trigger generates.

- `LOCALVERSION=-canopa` names the release `6.12.119-canopa`, and the
  script checks it. `make kernelrelease` ignores `CONFIG_LOCALVERSION`
  until `auto.conf` exists, so the suffix goes through the environment.
- `KBUILD_BUILD_USER`, `_HOST`, `_VERSION` and `_TIMESTAMP` (from
  `SOURCE_DATE_EPOCH`) make the build reproducible.
- Lockdown selects module signature verification. The build leaves the
  signing key empty and the modules unsigned, pending a release signing
  key. This avoids embedding a randomly generated certificate. A policy
  that enforces module signatures needs signed modules. The kernel still
  builds `certs/extract-cert` against `library/openssl`.
- Modules are stripped and installed under `/usr/lib/modules/RELEASE`
  with their depmod indexes, using the toolchain's `depmod`. `vmlinuz`,
  `config` and `System.map` go next to them, and the `build` link is
  removed. The manifest's `kernel-install` action installs the kernel at
  install time.
- `devel/vmlinux-h` ships `/usr/src/linux-RELEASE/vmlinux.h`, every
  kernel type as C, dumped from vmlinux's BTF by bpftool's bootstrap
  build (`make -C tools/bpf/bpftool vmlinux.h`, as Arch does).
  `system/systemd` compiles its BPF programs against it, since the build
  sandbox has no `/sys/kernel/btf/vmlinux`. With CO-RE the header does
  not need to match the running kernel exactly.

## Tests

None run.

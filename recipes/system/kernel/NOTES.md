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

The configuration is `x86_64_defconfig` plus `canopa.config`, merged with
`merge_config.sh` and `make olddefconfig`; the build fails if any line of
`canopa.config` did not survive. `canopa.config` explains its settings:
root on Btrfs booted by systemd-boot from a VFAT ESP without an
initramfs for NVMe, SATA and virtio disks; cgroups, namespaces, seccomp
and the other features systemd, Bubblewrap and CPS need; and no module
signing until the release key work is done.

- `LOCALVERSION=-canopa` names the release `6.12.119-canopa`, and the
  script checks it. `make kernelrelease` ignores `CONFIG_LOCALVERSION`
  until `auto.conf` exists, so the suffix goes through the environment.
- `KBUILD_BUILD_USER`, `_HOST`, `_VERSION` and `_TIMESTAMP` (from
  `SOURCE_DATE_EPOCH`) make the build reproducible.
- `x86_64_defconfig` builds `certs/extract-cert`, which needs libcrypto's
  headers, so the toolchain requests `library/openssl`.
- Modules are stripped and installed under `/usr/lib/modules/RELEASE`
  with their depmod indexes, using the toolchain's `depmod`. `vmlinuz`,
  `config` and `System.map` go next to them, and the `build` link is
  removed. The manifest's `kernel-install` action installs the kernel at
  install time.

## Tests

None run.

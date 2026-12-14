# system/kernel

- Upstream: https://www.kernel.org/
- Releases: https://www.kernel.org/ (the newest stable series) and
  https://cdn.kernel.org/pub/linux/kernel/v7.x/
- Source: kernel.org, through cdn.kernel.org.
- Book: none followed. The LFS inventory maps LFS 13.1-systemd section
  10.3 (Linux) to this recipe; the configuration is the tree's own.

The tree follows the newest stable release, as Arch, Fedora and CachyOS
do, rather than the book's kernel or a long-term series (6.12 until
2026-12-12). `devel/linux-headers`, `devel/bpftool` and `system/hyperv`
build from the same tarball and move with it (`docs/lfs-migration.md`).

## Build

The configuration is `distro.config` plus `canopa.config`, merged with
`merge_config.sh` and `make olddefconfig`. `distro.config` is Arch Linux's
`linux` configuration for the same release, copied unchanged from
https://gitlab.archlinux.org/archlinux/packaging/packages/linux/-/raw/7.3.8.arch1-1/config.x86_64
(its b2sum matches that tag's PKGBUILD). It builds every driver as a
module, so the kernel runs on real laptops and desktops (the reference
machine is a Dell XPS 9315: i915/xe, iwlwifi, SOF SoundWire audio, IPU6
camera, Thunderbolt), not only in VMs.

The build fails if `olddefconfig` drops or changes any line of
`canopa.config`, or any value `distro.config` sets that `canopa.config`
leaves alone (a module may become built in; version strings may differ).
The second check exists because a config from another release or patch
set loses settings silently: 6.12.119 renamed the memory hotplug option,
so hotplugged memory stayed offline, and Arch's ASLR setting needed a
patch Canopa did not apply. When a choice option is overridden, name the
deselected member in `canopa.config` too. To update the kernel, take
Arch's `config.x86_64` from the tag of the same release; for a release
Arch has not tagged, take the nearest, and the check names what changed.

Canopa applies none of Arch's patches. For 7.3 they are a sysctl to
disallow unprivileged user namespaces (on by default, so behaviour is
upstream's) and an i915 eDP wake fix.

`canopa.config` explains its settings: root on
Btrfs booted by systemd-boot from a VFAT ESP, with NVMe, SATA, virtio,
Btrfs and VFAT built in so a VM boots without an initramfs; cgroups,
namespaces, seccomp and the other features systemd, Bubblewrap and CPS
need; zstd-compressed modules and firmware; BTF type information for
the kernel and modules (`devel/pahole` encodes it from DWARF5), which
BPF CO-RE programs and sched_ext need; Rust; and the full 32 (16 for
32-bit tasks) bits of mmap ASLR, Ubuntu's setting, which needs
`CONFIG_EXPERT` as in Fedora and Ubuntu; the options `EXPERT` reveals
keep their hidden defaults; livepatching and `klp-build`; early lockdown;
and a panic QR code that holds the panic text itself on a black screen,
not a link to Arch's decoder on Arch's blue. The DWARF is zstd-compressed.
Even so, every driver's objects, combined objects and `.ko` files hold a
copy, and 7.3.8 peaks at 23.7 GB of `/build`, which the
cache's disk holds (`cps_build` in `tools/lib.sh`). Do not shrink the DWARF
instead: with `-fno-var-tracking`, pahole leaves out functions whose
parameter locations it cannot see, and 123 kfuncs (cpumask, arena,
sched_ext's `scx_bpf_error_bstr`…) lost their BTF; `resolve_btfids`
warns about each one, and this build should print none. Encrypted roots boot through an initramfs:
`system/kernel-initrd`, prebuilt for this exact build, or the one
`system/dracut`'s trigger generates. Bumping this recipe's version means
rebuilding `system/kernel-initrd` too; `tools/lint.sh` checks they agree. `CONFIG_ZRAM=m` is enabled for optional
zram swap, while `distro.config` leaves `CONFIG_ZSWAP_DEFAULT_ON=y` active
for disk-backed swap; systems that enable zram swap via `zram-generator`
should pass `zswap.enabled=0` (or disable `CONFIG_ZSWAP_DEFAULT_ON` in
`canopa.config` if Canopa later enables zram swap by default) to avoid
double compression.

- `LOCALVERSION=-canopa` names the release `7.3.8-canopa`, and the
  script checks it. `make kernelrelease` ignores `CONFIG_LOCALVERSION`
  until `auto.conf` exists, so the suffix goes through the environment.
- `KBUILD_BUILD_USER`, `_HOST`, `_VERSION` and `_TIMESTAMP` (from
  `SOURCE_DATE_EPOCH`) keep the build otherwise reproducible.
- Rust: `build/rust` and `devel/rust-bindgen` (with libclang from
  `library/llvm`) build the kernel's Rust code with GCC for the C side, as
  Arch does. The kernel compiles its own `core` and `alloc` from the
  standard library's source, which `devel/rust` does not ship, so the
  recipe pins upstream's `rust-src` component of the same version and
  points `RUST_LIB_SRC` at it. The script fails if `rustc` is another
  version: update the two together. `make rustavailable` runs before the
  configuration, so a broken toolchain fails there rather than dropping
  `CONFIG_RUST`.
- Modules are signed, as Arch and CachyOS sign theirs: kbuild generates a
  key pair in `certs/` (with `openssl` from `system/openssl`), embeds the
  certificate in the kernel, and `modules_install` signs every module with
  the private key, which is never installed and is gone with the build
  tree. Unsigned modules tainted the kernel ("module verification failed")
  on every boot and could not load under lockdown. The cost is
  reproducibility: each build has a new key, so two builds of the same
  recipe differ, and `cps repo reproducibility verify` reports
  `system/kernel` as not reproducible. A release signing key would make it
  reproducible again (issue #4, which #5's livepatch builds and #12's
  signed `vmlinuz` also wait on). The script checks that `xfs.ko.zst`
  carries a signature. Modules built outside the tree are not signed, so
  they taint the kernel and cannot load under lockdown until that key
  exists.
- Modules are stripped, signed and zstd-compressed at level 19 (Arch's
  level) and installed under `/usr/lib/modules/RELEASE` with
  `modules.order` and `modules.builtin*`. Their depmod indexes come from
  `system/kmod`'s `depmod` trigger (`DEPMOD=true` here), so packages can
  add modules under `updates/`; `system/kernel` requires `system/kmod` for
  it. `vmlinuz`, `config` and `System.map` go next to them. The
  manifest's `kernel-install` action installs the kernel at install time.
- The `debug.symbols` facet ships `vmlinux` as built and each module's
  DWARF (`objcopy --only-keep-debug` of the tree's unstripped `.ko`) under
  `/usr/lib/debug/lib/modules/RELEASE`, Fedora's layout, where crash,
  drgn and perf find them. It is off unless enabled
  (`cps facet set system/kernel:debug.symbols=true`).
- `devel/kernel-devel` ships `/usr/lib/modules/RELEASE/build`, the Kbuild
  tree for out-of-tree modules (`make -C /usr/lib/modules/RELEASE/build
  M=DIR`), with the files Arch's `linux-headers` ships: `.config`,
  `Makefile`, `Module.symvers`, `System.map`, `include/`, `scripts/`,
  `arch/x86`'s headers and Makefile, objtool, resolve_btfids, a few
  internal driver headers, and `rust/`'s `.rmeta` crates and proc macros
  for Rust modules. Its `vmlinux` is stripped to what module BTF needs.
  It is a package rather than a facet so its host tools' libelf and
  OpenSSL stay out of the kernel's closure. The script builds a C module
  and `samples/rust/rust_minimal.rs` against the installed tree, checks
  that each gets BTF, and that the tree did not change.
- Lockdown is upstream's, with no distribution patch tying it to Secure
  Boot: a signed UKI's command line sets `lockdown=integrity`, and
  `CONFIG_SECURITY_LOCKDOWN_LSM_EARLY` applies it before early parameters
  such as `acpi_rsdp=`. Under `integrity`, hibernation is refused and
  `kexec_file_load` wants a signed `vmlinuz` (issue #12).
- `CONFIG_LIVEPATCH` and `CONFIG_KLP_BUILD` give `/sys/kernel/livepatch`
  and `scripts/livepatch/klp-build` for `cps kernel livepatch`. Building
  a livepatch for a published kernel needs its build to be reproducible,
  which waits on the release signing key.
- `devel/vmlinux-h` ships `/usr/src/linux-RELEASE/vmlinux.h`, every
  kernel type as C, dumped from vmlinux's BTF by bpftool's bootstrap
  build (`make -C tools/bpf/bpftool vmlinux.h`, as Arch does).
  `system/systemd` compiles its BPF programs against it, since the build
  sandbox has no `/sys/kernel/btf/vmlinux`. With CO-RE the header does
  not need to match the running kernel exactly.

## Tests

None run.

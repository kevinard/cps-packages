# system/kernel-unsigned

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

This recipe produces the reproducible unsigned kernel (`system/kernel-unsigned`),
the Kbuild tree (`devel/kernel-devel`), and the BPF CO-RE header
(`devel/vmlinux-h`). `recipes/system/kernel` takes `system/kernel-unsigned`
and a digest-pinned detached-signature tarball produced outside the sandbox
by `tools/kernel-sign.sh`, attaches the signatures, compresses the modules,
and publishes the bootable `system/kernel` package.

## Build

The configuration is `distro.config` plus `canopa.config`, merged with
`merge_config.sh` and `make olddefconfig`. `distro.config` is Arch Linux's
`linux` configuration for the same release, copied unchanged from
https://gitlab.archlinux.org/archlinux/packaging/packages/linux/-/raw/7.3.11.arch1-1/config.x86_64
(its b2sum matches that tag's PKGBUILD). It builds every driver as a
module, so the kernel runs on real laptops and desktops (the reference
machine is a Dell XPS 9315: i915/xe, iwlwifi, SOF SoundWire audio, IPU6
camera, Thunderbolt), not only in VMs.

The build fails if `olddefconfig` drops or changes any line of
`canopa.config`, or any value `distro.config` sets that `canopa.config`
leaves alone (a module may become built in; version strings may differ, and
so may the settings the script lists because Arch builds with GCC).
The second check exists because a config from another release or patch
set loses settings silently: 6.12.119 renamed the memory hotplug option,
so hotplugged memory stayed offline, and Arch's ASLR setting needed a
patch Canopa did not apply. When a choice option is overridden, name the
deselected member in `canopa.config` too. To update the kernel, take
Arch's `config.x86_64` from the tag of the same release; for a release
Arch has not tagged, take the nearest, and the check names what changed.

Clang compiles the kernel (`CC=clang`), because kernel control-flow
integrity (`CONFIG_CFI`) needs it. The assembler for inline and `.S` code
is Clang's; the linker and binutils are GNU's, and GCC still builds the
host tools (#8). Clang costs two settings Arch has with GCC:
`USE_X86_SEG_SUPPORT` (per-CPU variables through named address spaces, an
optimization) and the DA9030/DA9034 regulator driver, which is for ARM
phones of the 2000s. LTO is off: Kconfig refuses Rust with LTO and BTF
together (#57). Out-of-tree modules must be built with Clang too:
`make -C /usr/lib/modules/RELEASE/build CC=clang M=DIR`. DKMS reads
`CONFIG_CC_IS_CLANG` and does so by itself.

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
copy, and 7.3.8 peaked at 23.7 GB of `/build`, which the
cache's disk holds (`cps_build` in `tools/lib.sh`). Do not shrink the DWARF
instead: with `-fno-var-tracking`, pahole leaves out functions whose
parameter locations it cannot see, and 123 kfuncs (cpumask, arena,
sched_ext's `scx_bpf_error_bstr`…) lost their BTF; `resolve_btfids`
warns about each one, and this build should print none. `CONFIG_ZRAM=m` is
enabled for optional zram swap, while `distro.config` leaves
`CONFIG_ZSWAP_DEFAULT_ON=y` active for disk-backed swap; systems that
enable zram swap via `zram-generator` should pass `zswap.enabled=0` (or
disable `CONFIG_ZSWAP_DEFAULT_ON` in `canopa.config` if Canopa later
enables zram swap by default) to avoid double compression.

- `LOCALVERSION=-canopa` names the release `7.3.11-canopa`, and the
  script checks it. `make kernelrelease` ignores `CONFIG_LOCALVERSION`
  until `auto.conf` exists, so the suffix goes through the environment.
- `KBUILD_BUILD_USER`, `_HOST`, `_VERSION` and `_TIMESTAMP` (from
  `SOURCE_DATE_EPOCH`) keep the build reproducible.
- Rust: `build/rust` and `devel/rust-bindgen` (with libclang from
  `library/llvm`) build the kernel's Rust code, with kCFI type hashes that
  match Clang's (`CFI_ICALL_NORMALIZE_INTEGERS`). The kernel compiles its own `core` and `alloc` from the
  standard library's source, which `devel/rust` does not ship, so the
  recipe pins upstream's `rust-src` component of the same version and
  points `RUST_LIB_SRC` at it. The script fails if `rustc` is another
  version: update the two together. `make rustavailable` runs before the
  configuration, so a broken toolchain fails there rather than dropping
  `CONFIG_RUST`.
- Persistent signing key and reproducibility: `CONFIG_MODULE_SIG_KEY=""`
  and `# CONFIG_MODULE_SIG_ALL is not set` prevent kbuild from generating
  an ephemeral build-time key, while `CONFIG_SYSTEM_TRUSTED_KEYS` embeds
  the checked-in public certificate bundle `canopa-trusted-keys.pem` into
  `.builtin_trusted_keys`. Modules are signed over SHA-512
  (`CONFIG_MODULE_SIG_SHA512=y`), the only digest the kernel accepts with
  ML-DSA; `vmlinuz`'s PE signature stays RSA and SHA-256. `CONFIG_MODULE_SIG_FORCE` stays unset on the default
  kernel so users can opt into enforcement via `module.sig_enforce=1` on
  the kernel command line (hardened variants set `CONFIG_MODULE_SIG_FORCE=y`).
  Modules are installed stripped and uncompressed
  (`CONFIG_MODULE_COMPRESS_ALL=`) under `/usr/lib/kernel-unsigned/RELEASE`
  so `tools/kernel-sign.sh` can sign their exact bytes and `system/kernel`
  can attach the detached signatures and compress them once.
- Key rotation: `canopa-trusted-keys.pem` may hold multiple concatenated
  X.509 certificates. For a planned rotation (including live
  `kexec_file_load` handover under lockdown), append the new public cert
  for a bridge release, switch `tools/kernel-sign.sh` to the new key, then
  drop the old cert in a later release (or move a compromised cert to
  `CONFIG_SYSTEM_REVOCATION_KEYS`). Until production signing infrastructure
  is online, `canopa-trusted-keys.pem` holds staging certificates
  generated with `tools/kernel-sign.sh gen-staging` (private keys in
  `.cache/keys/`, never committed).
- Post-quantum module signatures (#65): the bundle holds an ML-DSA-65
  certificate beside the RSA one, and `CONFIG_CRYPTO_MLDSA=y` lets the
  kernel verify with it before any module loads. Nothing is signed with it
  yet; switching needs only new signatures and a rebuild of
  `system/kernel`. PE signatures have no ML-DSA in `sbsigntools`, so the
  RSA certificate stays for `vmlinuz`.
- Debug symbols (`vmlinux` as built and each module's `.ko.debug`) are
  installed under `/usr/lib/debug/kernel-unsigned/RELEASE` with
  `facet=#null` so CPS skips re-stripping them and installs them into
  `system/kernel`'s build toolchain without colliding with
  `/usr/lib/debug/lib/modules/RELEASE`. `system/kernel` republishes them
  under `/usr/lib/debug/lib/modules/RELEASE` in its `debug.symbols` facet.
- `devel/kernel-devel` ships `/usr/lib/modules/RELEASE/build`, the Kbuild
  tree for out-of-tree modules (`make -C /usr/lib/modules/RELEASE/build
  M=DIR`) and `scripts/sign-file` (used by `system/kernel` and
  livepatch builds), with the files Arch's `linux-headers`
  ships: `.config`, `Makefile`, `Module.symvers`, `System.map`,
  `include/`, `scripts/`, `arch/x86`'s headers and Makefile, objtool,
  resolve_btfids, a few internal driver headers, and `rust/`'s `.rmeta`
  crates and proc macros for Rust modules. Its `vmlinux` is stripped to
  what module BTF needs. It is a package rather than a facet so its host
  tools' libelf and OpenSSL stay out of the kernel's closure. The script
  builds a C module and `samples/rust/rust_minimal.rs` against the
  installed tree, checks that each gets BTF, and that the tree did not
  change.
- Lockdown is upstream's, with no distribution patch tying it to Secure
  Boot: a signed UKI's command line sets `lockdown=integrity`, and
  `CONFIG_SECURITY_LOCKDOWN_LSM_EARLY` applies it before early parameters
  such as `acpi_rsdp=`. Under `integrity`, hibernation is refused and
  `kexec_file_load` verifies the PE-signed `vmlinuz` attached by
  `system/kernel`.
- `CONFIG_LIVEPATCH` and `CONFIG_KLP_BUILD` give `/sys/kernel/livepatch`
  and `scripts/livepatch/klp-build` for `cps kernel livepatch`.
  `klp-build` needs `objtool klp`, which objtool silently leaves out when
  `library/xxhash` is missing, so the script checks for it.
- Hardening beyond Arch's configuration (ANSSI BP-028, #52). Arch already
  sets most of BP-028's kernel options (`STRICT_KERNEL_RWX`,
  `HARDENED_USERCOPY`, `INIT_ON_ALLOC_DEFAULT_ON`, `INIT_STACK_ALL_ZERO`,
  `SLAB_FREELIST_HARDENED`, `LIST_HARDENED`, `BPF_UNPRIV_DEFAULT_OFF`,
  Yama, Landlock). `canopa.config` adds what costs nothing on current
  userspace, and #76 and #8 what linux-hardened, Fedora or KSPP set and
  costs little:
  - `CONFIG_CFI`: every indirect call checks that its target has the called
    function type. On processors with IBT the kernel switches to FineIBT at
    boot. A violation is an oops; `cfi=warn` on the command line only
    reports it, `cfi=off` turns the checks off.
  - `CONFIG_KMALLOC_PARTITION_CACHES`: kmalloc uses 16 sets of caches,
    chosen by the allocated type (`KMALLOC_PARTITION_TYPED`, which needs
    Clang 22; GCC could only pick by call site). `CONFIG_SLAB_MERGE_DEFAULT`
    is off, so caches of one size stay separate; `slab_merge` on the command
    line merges them again. Together they cost about 8 MB of slab memory
    after boot in a small VM, and no measurable time.
  - `CONFIG_BUG_ON_DATA_CORRUPTION`: a corrupted list or similar is an oops,
    not a warning.
  - No `CONFIG_MODULE_FORCE_LOAD` and no
    `CONFIG_MODULE_ALLOW_MISSING_NAMESPACE_IMPORTS`: a module built for
    another kernel or using internal symbols it does not declare fails to
    load.
  - `CONFIG_X86_INTEL_TSX_MODE_OFF`: Arch's and upstream's `auto` leaves
    TSX on where the processor claims no TAA; `tsx=on` restores it.
  - `CONFIG_LEGACY_VSYSCALL_NONE`: no legacy vsyscall page. Glibc has used
    the vDSO since 2.14; only pre-2012 static binaries call the fixed
    address, and `vsyscall=xonly` on the command line brings it back.
  - No `CONFIG_X86_X32_ABI`: nothing builds for x32, and its system calls
    escape audit rules written for the 64- and 32-bit ABIs. i386 emulation
    stays, for 32-bit games and Wine; `ia32_emulation=0` turns it off.

  Evaluated and left alone on the default kernel:
  - `CONFIG_IOMMU_DEFAULT_DMA_STRICT` (#74): strict mode invalidates IOTLB
    entries on every DMA unmap instead of in batches, which costs
    throughput on fast NICs and NVMe arrays. Fedora, Ubuntu and Arch use
    lazy mode, and untrusted devices (Thunderbolt) are strict either way.
    `iommu.strict=1` turns it on, as `system/canopa-server-hardened`
    recommends. Intel's IOMMU stays off by default as in Arch
    (`INTEL_IOMMU_DEFAULT_ON` unset), since some older integrated graphics
    break with it.
  - `CONFIG_MODULE_SIG_FORCE` and `CONFIG_KEXEC_SIG_FORCE`: the signed
    UKI's `lockdown=integrity` already refuses unsigned modules and
    unsigned kexec images, and an unsigned UKI is a development setup where
    forcing would only get in the way. `module.sig_enforce=1` forces module
    signatures without lockdown. A hardened kernel flavour would set both.
  - `CONFIG_INIT_ON_FREE_DEFAULT_ON`: zeroing every freed page costs a few
    percent on allocation-heavy workloads (kernel builds, networking);
    `init_on_free=1` turns it on where that is wanted.
  - `CONFIG_DEVMEM`: kept, with Arch's `STRICT_DEVMEM` and
    `IO_STRICT_DEVMEM`, which already limit `/dev/mem` to non-RAM regions
    not claimed by a driver. Lockdown refuses `/dev/mem` entirely. flashrom's
    internal programmer and some vendor BIOS tools still need it without
    lockdown.
  - Unprivileged user namespaces (`CONFIG_USER_NS`): kept, and Arch's patch
    adding a sysctl to disable them is not applied. CPS builds, Bubblewrap,
    Flatpak and browser sandboxes need them. BP-028 Reinforced restricts
    them; on such a host, cap `user.max_user_namespaces` for accounts that
    run no sandboxes, or confine them with an LSM policy, rather than
    turning them off for everything.
  - `page_alloc.shuffle=1` and BP-028 R8's other boot
    parameters: command-line settings, left to the image's UKI command
    line (`CONFIG_SHUFFLE_PAGE_ALLOCATOR` is built in, so
    `page_alloc.shuffle=1` works).
- SELinux is built in (Arch's `CONFIG_SECURITY_SELINUX=y`) but not in
  `CONFIG_LSM`, so it stays inactive and costs nothing unless the command
  line adds it: an image with a policy boots with
  `lsm=landlock,lockdown,yama,integrity,selinux,bpf`.
- `devel/vmlinux-h` ships `/usr/src/linux-RELEASE/vmlinux.h`, every
  kernel type as C, dumped from vmlinux's BTF by bpftool's bootstrap
  build (`make -C tools/bpf/bpftool vmlinux.h`, as Arch does).
  `system/systemd` compiles its BPF programs against it, since the build
  sandbox has no `/sys/kernel/btf/vmlinux`. With CO-RE the header does
  not need to match the running kernel exactly.

## Livepatches

`tools/kernel-livepatch.sh DIR -- COMMAND` runs COMMAND (canopa-tools'
`livepatch-build.sh`) in a tree configured as the published kernel. klp-build
compares a kernel built with and without the patch, and makes both builds
itself: it starts with `make clean` and compiles with other flags than this
recipe, so a tree that is already built would save nothing. The script
therefore only runs this recipe's published script up to the configuration,
under `cps develop` with the pinned toolchain and sources. It fails if
`.config` or the release differs from the published one. The published
`vmlinux` (from the debug files above) goes into the tree to name the kernel
to patch by its GNU build ID.

DIR is `/build/workspace` in the session. It receives the published
`vmlinux` and `config` and holds the patch, keys and output. COMMAND gets
the recipe's kbuild variables, `CC=clang` in `MAKEFLAGS` among them. The
toolchain requests `devel/patchutils` (klp-build's `recountdiff`) for this
alone. It also requests `system/cps`, which livepatches no longer need: drop
it and its comment at the next bump. Livepatches
apply to the rolling kernel too, but they matter most on a release track's
kernel, which stays on one stable series between reboots.

The module signing key must be readable inside the `cps develop` sandbox,
so it has to be a file under `DIR` (or a signer program there): a
`pkcs11:` URI cannot reach an HSM from the offline sandbox. Signing the
livepatch module outside the sandbox, the way `tools/kernel-sign.sh` signs
the kernel, needs `livepatch-build.sh` to emit an unsigned module
(kevinard/cps#143).

## Tests

None run.

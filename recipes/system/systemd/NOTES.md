# system/systemd

- Upstream: https://systemd.io/ (https://github.com/systemd/systemd)
- Releases: https://github.com/systemd/systemd/tags
- Source: GitHub tag archive (`codeload.github.com`)
- Book: none followed. The LFS inventory maps LFS 13.1-systemd section 8.77 (Systemd) here, but the recipe predates the LFS import and builds its own way. The version follows the LFS development book (r13.1-42-systemd); see `docs/lfs-migration.md`.

## Patches

- `0001-core-set-RUNPATH-on-libsystemd-core.patch`: links `libsystemd-core` with the same `install_rpath` as systemd's executables. Without a RUNPATH its dependency on `libsystemd-shared` does not resolve on its face, so CPS's generated library dependencies would require a capability that nothing provides. Not upstream; Canopa-specific packaging fix.

## Build

- Two packages: `library/systemd` (`libsystemd`, `libudev`, their headers and pkg-config files) and `system/systemd` (everything else). The split lets a package link the client libraries without needing systemd itself to build. The two manifests must not match the same path.
- `-Dauto_features=disabled`, then every feature whose library the tree packages, enabled by name so a missing request fails the build instead of silently dropping the feature. This follows Arch, which builds with nearly everything on: systemd 262 loads most optional libraries with `dlopen()` when a feature is first used, so they are build inputs, not runtime dependencies, and CPS generates no `require` for them. On: libblkid, libmount and libfdisk from `system/util-linux`, seccomp, PAM, ACLs, kmod, zlib/xz/lz4/zstd, OpenSSL, libidn2, PCRE2, libcrypt, libcryptsetup and its token plugins, libfido2, TPM2 (`library/tpm2-tss`, LUKS2 unlock and `systemd-pcrlock`), audit, elfutils (`library/libdw`, backtraces in `systemd-coredump`), libcurl, libarchive, pwquality, p11-kit (PKCS#11 tokens), qrencode (recovery keys as QR codes); polkit (no library is linked), ukify, repart, nspawn, homed, the `resolve` and `mymachines` NSS modules, the manual pages, and the BPF framework (`RestrictFileSystems=`, `RestrictNetworkInterfaces=`, `SocketBindAllow=`/`SocketBindDeny=`; see below). Off: xkbcommon (it would pull the X11 libraries into the bootstrap closure), gnutls and microhttpd (only the remote journal uses them, and libmicrohttpd is not packaged), the remote journal, importd and sysupdate (CPS installs and updates images), vmspawn (no QEMU), AppArmor and SELinux (no policy is packaged), and gcrypt (#38): since 262 journal sealing (FSS, `journalctl --setup-keys`) uses OpenSSL, and `HAVE_GCRYPT` reaches only `src/test`, which `-Dtests=false` does not build.
- Arch's defaults, each a policy choice: `-Ddefault-dnssec=no` (DNSSEC validation breaks name resolution behind captive portals and broken home routers), `-Ddns-over-tls=openssl`, Arch's fallback resolvers ordered by privacy policy (Quad9, Cloudflare, then Google; upstream lists Cloudflare and Google first), `-Ddefault-kill-user-processes=false` (`tmux` and `screen` survive logout), and `-Dfallback-hostname=canopa`, matching the kernel's `CONFIG_DEFAULT_HOSTNAME`. The NTP fallback stays upstream's Google servers: Arch uses its own NTP pool vendor zone, which Canopa does not have.
- Manual pages need `xsltproc`, the DocBook XSL stylesheets (found through `XML_CATALOG_FILES`, as no trigger builds the catalog in a toolchain) and `python-lxml` for the indices. `library/systemd` takes the section 3 pages, as Arch's `systemd-libs` does, and `system/systemd-ukify` takes `ukify.1`.
- Translations are built with `msgfmt` from `devel/gettext` and ship in `system/systemd`.
- libcryptsetup comes through an ordered request; `system/lvm2` takes libudev through a bootstrap request, which breaks the cycle. libfido2 links libudev itself, so systemd requests it with `bootstrap=#true`, and the script enables FIDO2 only when `pkg-config` finds it.
- The BPF framework compiles systemd's BPF programs with Clang's BPF target and turns them into skeletons with `bpftool`. The sandbox has no `/sys/kernel/btf/vmlinux`, so they build against `devel/vmlinux-h` from `system/kernel` (`-Dvmlinux-h=provided`). `devel/llvm` and `devel/bpftool` build after systemd (LLVM requests Git, which reaches systemd through GnuPG, OpenLDAP and Cyrus SASL), so both come through bootstrap requests, and so does `devel/vmlinux-h`, since the kernel builds after them (its Rust support requests LLVM); CO-RE programs do not need the header of the exact kernel they run on. The script enables the framework only when `bpftool`, the header and a BPF-capable `clang` are present. At run time systemd loads `libbpf.so.1` with `dlopen()`; `system/canopa-base` requires `library/libbpf`.
- `system/systemd-ukify` holds `ukify` and its kernel-install plugin, with Python and `library/python-pefile`, so that images without UKIs need no Python. Its explicit `file` actions take the two paths from `system/systemd`'s `usr/bin/*` and `usr/lib/kernel/**` collect rules.
- `-Dpam=enabled` with an ordered request for `library/linux-pam`. Linux-PAM links an earlier build of `library/systemd` through a bootstrap request, so it builds first (`docs/bootstrap.md`, Build cycles).
- `-Dinstall-sysconfdir=false` and `-Dcreate-log-dirs=false`: nothing goes into `/var`, and the only file in `/etc` is the BLFS `/etc/pam.d/systemd-user` policy, written by the script. tmpfiles.d creates `/var` state at boot.
- The hwdb is built by the `hwdb` trigger on the installed system.
- `-Drpmmacrosdir=no` (#39), as Arch and Debian: `macros.systemd` is for RPM spec files, and Canopa does not use RPM.
- `-Dcompat-sysv-interfaces=false` (#40), as Arch and Debian. It drops the `runlevel0.target` to `runlevel6.target` aliases, which nothing in the tree uses, and `tmpfiles.d/legacy.conf`, which created `/run/lock` and the `/var/lock` link. `system/filesystem` creates both instead.
- `-Dsbat-distro-version` names the recipe's version and revision, so it changes with every bump.

## Services

Unit policy is default-off, as on Arch. `99-default.preset` says `disable *`; it sorts after upstream's `90-systemd.preset`, so upstream's list still applies first: getty, `remote-fs.target`, resolved, timesyncd, userdbd and the rest. `85-canopa.preset` sorts before upstream's and turns off what Canopa leaves to the role: systemd-networkd and its helpers (`system/canopa-server` enables them, `system/canopa-desktop` uses NetworkManager) and homed. Before revision 5 there was no `disable *`, and systemd's first-boot `preset-all` enabled every installed unit with an `[Install]` section, greetd and SDDM together when both were installed, and the opt-in `cps-uefi-bless.service` included. See `system/canopa-base/NOTES.md` for the role and hardware presets.

## Tests

Upstream tests are disabled (`-Dtests=false`). `docs/lfs-migration.md` records this; the reason is not recorded.

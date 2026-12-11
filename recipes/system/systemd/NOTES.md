# system/systemd

- Upstream: https://systemd.io/ (https://github.com/systemd/systemd)
- Releases: https://github.com/systemd/systemd/tags
- Source: GitHub tag archive (`codeload.github.com`)
- Book: none followed. The LFS inventory maps LFS 13.1-systemd section 8.77 (Systemd) here, but the recipe predates the LFS import and builds its own way. The version follows the LFS development book (r13.1-42-systemd); see `docs/lfs-migration.md`.

## Patches

- `0001-core-set-RUNPATH-on-libsystemd-core.patch`: links `libsystemd-core` with the same `install_rpath` as systemd's executables. Without a RUNPATH its dependency on `libsystemd-shared` does not resolve on its face, so CPS's generated library dependencies would require a capability that nothing provides. Not upstream; Canopa-specific packaging fix.

## Build

- Two packages: `library/systemd` (`libsystemd`, `libudev`, their headers and pkg-config files) and `system/systemd` (everything else). The split lets a package link the client libraries without needing systemd itself to build. The two manifests must not match the same path.
- `-Dauto_features=disabled` with only the features whose libraries the tree packages, each enabled by name: libblkid, libmount and libfdisk from `system/util-linux`, seccomp, PAM, ACLs, kmod, zlib/xz/lz4/zstd, OpenSSL, libidn2, PCRE2, libcryptsetup and its token plugins, and libfido2; polkit (logind and the other services ask polkit over D-Bus; no library is linked), ukify, repart, nspawn, and the `resolve` and `mymachines` NSS modules. These cover a laptop with a LUKS2 root, FIDO2 unlock, unified kernel images and a desktop session. Off: TPM2 (tpm2-tss is not packaged), xkbcommon (it would pull the X11 libraries into the bootstrap closure), elfutils (libdw for coredump backtraces), gcrypt, gnutls, curl, microhttpd, libarchive, qrencode, pwquality, p11-kit, homed, importd, sysupdate, the remote journal, vmspawn, man pages.
- libcryptsetup comes through an ordered request; `system/lvm2` takes libudev through a bootstrap request, which breaks the cycle. libfido2 links libudev itself, so systemd requests it with `bootstrap=#true`, and the script enables FIDO2 only when `pkg-config` finds it.
- `system/systemd-ukify` holds `ukify` and its kernel-install plugin, with Python and `library/python-pefile`, so that images without UKIs need no Python. Its explicit `file` actions take the two paths from `system/systemd`'s `usr/bin/*` and `usr/lib/kernel/**` collect rules.
- `-Dpam=enabled` with an ordered request for `library/linux-pam`. Linux-PAM links an earlier build of `library/systemd` through a bootstrap request, so it builds first (`docs/bootstrap.md`, Build cycles).
- `-Dinstall-sysconfdir=false` and `-Dcreate-log-dirs=false`: nothing goes into `/var`, and the only file in `/etc` is the BLFS `/etc/pam.d/systemd-user` policy, written by the script. tmpfiles.d creates `/var` state at boot.
- The hwdb is built by the `hwdb` trigger on the installed system.
- `-Dsbat-distro-version` names the recipe's version and revision, so it changes with every bump.

## Tests

Upstream tests are disabled (`-Dtests=false`). `docs/lfs-migration.md` records this; the reason is not recorded.

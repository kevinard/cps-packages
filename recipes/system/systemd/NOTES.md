# system/systemd

- Upstream: https://systemd.io/ (https://github.com/systemd/systemd)
- Releases: https://github.com/systemd/systemd/tags
- Source: GitHub tag archive (`codeload.github.com`)
- Book: none followed. The LFS inventory maps LFS 13.1-systemd section 8.77 (Systemd) here, but the recipe predates the LFS import and builds its own way. The version follows the LFS development book (r13.1-42-systemd); see `docs/lfs-migration.md`.

## Patches

- `0001-core-set-RUNPATH-on-libsystemd-core.patch`: links `libsystemd-core` with the same `install_rpath` as systemd's executables. Without a RUNPATH its dependency on `libsystemd-shared` does not resolve on its face, so CPS's generated library dependencies would require a capability that nothing provides. Not upstream; Canopa-specific packaging fix.

## Build

- Two packages: `library/systemd` (`libsystemd`, `libudev`, their headers and pkg-config files) and `system/systemd` (everything else). The split lets a package link the client libraries without needing systemd itself to build. The two manifests must not match the same path.
- `-Dauto_features=disabled` with only the features whose libraries the tree packages: libblkid and libmount from `system/util-linux`, seccomp, PAM, EFI and systemd-boot. Other optional features stay off until their libraries have recipes.
- `-Dpam=enabled` with an ordered request for `library/linux-pam`. Linux-PAM links an earlier build of `library/systemd` through a bootstrap request, so it builds first (`docs/bootstrap.md`, Build cycles).
- `-Dinstall-sysconfdir=false` and `-Dcreate-log-dirs=false`: nothing goes into `/var`, and the only file in `/etc` is the BLFS `/etc/pam.d/systemd-user` policy, written by the script. tmpfiles.d creates `/var` state at boot.
- The hwdb is built by the `hwdb` trigger on the installed system.
- `-Dsbat-distro-version` names the recipe's version and revision, so it changes with every bump.

## Tests

Upstream tests are disabled (`-Dtests=false`). `docs/lfs-migration.md` records this; the reason is not recorded.

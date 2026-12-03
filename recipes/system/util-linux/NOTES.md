# system/util-linux

- Upstream: https://github.com/util-linux/util-linux
- Releases: https://cdn.kernel.org/pub/linux/utils/util-linux/
- Source: kernel.org (`cdn.kernel.org`)
- Book: none followed. The LFS inventory maps LFS 13.1-systemd section 8.81 (Util-linux) here, but the recipe predates the LFS import and builds its own way.

## Build

- Upstream's default program set, minus what Canopa takes from elsewhere: `kill` comes from `system/coreutils`, and `login`, `su` and `nologin` from `system/shadow`. `sulogin` (which systemd's emergency and rescue targets run) links libxcrypt, and `cfdisk`, `setterm`, `ul` and `more` link ncurses. `runuser` is not enabled: it needs Linux-PAM, whose Meson build needs Python, which links libuuid, so it would need a bootstrap request. libcap-ng has no recipe yet, and libsystemd support stays off because `system/systemd` builds against util-linux.
- `--disable-makeinstall-chown` and `--disable-makeinstall-setuid`: the manifest makes `mount` and `umount` setuid root and `wall` and `write` setgid `tty`, since the build runs unprivileged.
- The package ships its own `sysusers.d` entry for the `tty` group (GID 5, as systemd's `basic.conf` has it), so it installs without systemd; see `docs/accounts.md`.
- A few programs install through `usrsbin_execdir`, which `--sbindir` does not move, so the script moves `usr/sbin` into `usr/bin`.

## Tests

None run; nothing records why.

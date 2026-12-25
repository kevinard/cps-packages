# system/util-linux

- Upstream: https://github.com/util-linux/util-linux
- Releases: https://cdn.kernel.org/pub/linux/utils/util-linux/
- Source: kernel.org (`cdn.kernel.org`)
- Book: none followed. The LFS inventory maps LFS 13.1-systemd section 8.81 (Util-linux) here, but the recipe predates the LFS import and builds its own way.

## Build

- Upstream's default program set, minus what Canopa takes from elsewhere: `kill` comes from `system/coreutils`, and `chfn`, `chsh` and `newgrp` from `system/shadow` (as on Arch, Fedora and Ubuntu). `sulogin` (which systemd's emergency and rescue targets run) links libxcrypt, and `cfdisk`, `setterm`, `ul` and `more` link ncurses. `nologin` is built here (#16); shadow no longer ships it. libcap-ng support is not built.
- libsystemd (#72): `wall` and `write` take the terminals to write to from logind's sessions, since nothing maintains `/run/utmp` any more. `system/systemd` builds against util-linux, so `library/systemd` is a bootstrap request (`docs/bootstrap.md`); a stage 1 build without it uses utmp. The script checks that `configure` found it.
- `--disable-last` (#72): `last` comes from `system/wtmpdb`. `lastb` read `/var/log/btmp`, which nothing writes.
- `login`, `su` and `runuser` need Linux-PAM and are built by `system/util-linux-login`, a second recipe on the same tarball (#16). They stay out of this package on purpose: `devel/python` links libuuid, so this package is in the toolchain of every Python and Meson recipe, and a PAM build here would put libpam, and through it libsystemd, libnsl, libtirpc and libgdbm, into all of those toolchains, where `auto` features would start to find them. It would also need `library/linux-pam` as a bootstrap request (Linux-PAM builds with Meson, which needs Python), so stage 1 would build it without PAM and without `su`, which the manifest's setuid `file` action requires.
- The build uses the tree's default compiler flags (CONTRIBUTING.md, "Compiler flags"), which include `_FORTIFY_SOURCE=3`.
- `--disable-makeinstall-chown` and `--disable-makeinstall-setuid`: the manifest makes `mount` and `umount` setuid root and `wall` and `write` setgid `tty`, since the build runs unprivileged.
- The package ships its own `sysusers.d` entry for the `tty` group (GID 5, as systemd's `basic.conf` has it), so it installs without systemd; see `docs/accounts.md`.
- A few programs install through `usrsbin_execdir`, which `--sbindir` does not move, so the script moves `usr/sbin` into `usr/bin`.

## Tests

None run; nothing records why.

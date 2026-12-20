# system/shadow

- Upstream: https://github.com/shadow-maint/shadow
- Releases: https://github.com/shadow-maint/shadow/releases
- Source: the `shadow-4.20.3.tar.xz` asset of the GitHub release.
- Book: LFS 13.1-systemd, section 8.30 (Shadow), rebuilt with Linux-PAM
  as https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/shadow.html
  does. The version follows the LFS development book (r13.1-42-systemd);
  see `docs/lfs-migration.md`.

## Build

Shadow is built with Linux-PAM and the BLFS service policies, as
canopa-linux's `pam-system-transition` batch rebuilt it
(`docs/bootstrap.md`). The script checks that `config.h` defines
`USE_PAM`.

- The `sed` edits are the book's: they skip the `getspnam.3` and
  `passwd.5` manual pages (man-pages has better ones), switch
  `login.defs` to yescrypt, move the mail spool to `/var/mail`, and drop
  `/bin` and `/sbin` from its `PATH` values.
- `--disable-logind` is set; the reason is not recorded.
- `--with-selinux` (#51): `useradd`, `usermod` and `userdel` keep the
  SELinux labels of the files they write and take `-Z` to map a user to
  an SELinux user through libsemanage. Configure needs both
  `library/libselinux` and `library/libsemanage`, and the script checks
  that `config.h` defines `WITH_SELINUX`. Without a loaded policy
  libselinux reports SELinux disabled, and the tools behave as before.
- `--with-audit`: the account tools log their changes to the audit
  subsystem, as on Arch and Fedora. libsemanage links libaudit, so the
  toolchain had it either way; the request and the flag make it
  explicit rather than detected.
- `login`, `su` and `nologin` come from util-linux, as on Arch, Fedora
  and Ubuntu (#16): `--without-su` leaves `su` out, and the script deletes
  `login`, `nologin` and their manual pages. `system/util-linux-login`
  ships `login`, `su`, `runuser` and their PAM files, `system/util-linux`
  ships `nologin`. `system/canopa-base` requires `system/util-linux-login`;
  CPS hands the preserved `/etc/pam.d/login` and `/etc/pam.d/su` over to
  the new owner with any local edits. `chfn`, `chsh`, `newgrp`
  and `sg` stay here (util-linux builds with `--disable-chfn-chsh` and
  `--disable-newgrp`).
- `pamddir=` keeps upstream's PAM files out; the script writes the
  book's `/etc/pam.d` files for `passwd`, `chpasswd`, `newusers`, `chage`
  and the other account tools. They include
  `system-account` and `system-session` (from Linux-PAM), `system-auth`
  (from `system/libcap-pam`) and `system-password` (from
  `system/libpwquality-tools`), so the manifest requires those packages.
- The `login.defs` settings that PAM now controls are commented out, and
  `/etc/limits` and `/etc/login.access` become `.NOUSE`, as BLFS does.
- `/etc/default/useradd` sets `CREATE_MAIL_SPOOL=no`, and empty
  `/etc/subuid` and `/etc/subgid` are installed.
- The setuid bits of `passwd`, `newuidmap` and the other tools are set in
  the manifest.
- The build uses the tree's default compiler flags (CONTRIBUTING.md,
  "Compiler flags").

## Tests

None run.

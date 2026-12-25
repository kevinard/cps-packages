# system/util-linux-login

- Upstream: https://github.com/util-linux/util-linux
- Releases: https://cdn.kernel.org/pub/linux/utils/util-linux/
- Source: kernel.org (`cdn.kernel.org`), the tarball `system/util-linux`
  builds. Update both recipes together.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/util-linux

## Build

`login`, `su` and `runuser` from util-linux, which Arch, Fedora and
Ubuntu use instead of Shadow's (#16): `runuser` exists only here, and `su`
has `--pty`, `--whitelist-environment` and separate PAM services for
`su` and `su -`. Shadow keeps the account tools, `chfn`, `chsh` and
`newgrp`; `system/util-linux` ships `nologin`.

They are a recipe of their own instead of part of `system/util-linux`,
which Arch does in one package, because util-linux is in every Python
and Meson toolchain (`devel/python` links libuuid): a PAM build there
would put libpam, libsystemd, libnsl, libtirpc and libgdbm into all of
them, and would need `library/linux-pam` as a bootstrap request, so stage
1 would build util-linux without PAM and without the setuid `su` that its
manifest names. This recipe requests Linux-PAM as an ordinary package and
builds after it. `system/canopa-base` requires this package, as it
requires `system/shadow`.

`./configure --disable-all-programs --enable-login --enable-su
--enable-runuser` builds only the three programs and lastlog2; the explicit `--enable`
fails the build if the PAM headers are missing. `su` is setuid root
through the manifest (`--disable-makeinstall-setuid`).

`liblastlog2`, `lastlog2` and `pam_lastlog2` (#72) keep each user's last
login in an SQLite database, `/var/lib/lastlog/lastlog2.db`, with 64-bit
timestamps. They are here and not in `system/util-linux` so that SQLite
stays out of the Python and Meson toolchains. `lastlog2-import.service`,
which `system/canopa-base` enables, imports an old `/var/log/lastlog` once
and renames it. `library/wtmpdb/NOTES.md` describes the transition from
utmp, wtmp and lastlog.

## PAM policies

The script writes the services `login`, `runuser` and `runuser-l` as
preserved files in `/etc/pam.d`, and `su` and `su-l` as vendor files in
`/usr/lib/pam.d`, which libpam reads when `/etc/pam.d` has no file of the
same name. A role or an administrator replaces `su` there without
editing this package's file: `system/canopa-server-hardened` ships an
`/etc/pam.d/su` that admits only `wheel`. All of them are on the tree's shared
stacks (#31). `system-auth` (from `system/libcap-pam`) carries
`pam_faillock`, and `system-session` (from `library/linux-pam`) carries
`pam_keyinit`, `pam_limits` and `pam_env`, so no service lists them.

- `login`, as `greetd`'s: `auth include system-auth`, `account required
  pam_nologin.so` and `account include system-account`, `password include
  system-password`, `session include system-session`. Shadow's version
  also had `pam_faildelay` (3 s) and `pam_access`; `login` itself sleeps
  `FAIL_DELAY` seconds (5 by default) after a failure, faillock locks the
  account after three, and `access.conf` was empty. `pam_lastlog2` shows
  and records the last login, and `pam_wtmpdb` adds the login to the
  history; a leading `-` keeps logins working where `system/wtmpdb` is not
  installed.
- `su`, as Arch's and Fedora's: `pam_rootok` lets root through, everyone
  else authenticates as the target user; then the account, password and
  session stacks. `su-l` includes `su` for each phase, as Fedora's does.
- `runuser`, as Arch's: `pam_rootok` for the credential call and the
  session stack. `runuser` refuses non-root callers and runs neither
  `pam_authenticate` nor `pam_acct_mgmt`. `runuser-l` includes `runuser`.

The manifest requires `system/libcap-pam` (which requires Linux-PAM, the
owner of `system-account` and `system-session`) and
`system/libpwquality-tools` (`system-password`).

## Tests

None run, as in `system/util-linux`.

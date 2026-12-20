# library/linux-pam

- Upstream: https://github.com/linux-pam/linux-pam
- Releases: https://github.com/linux-pam/linux-pam/releases
- Source: the project's GitHub release asset. The prebuilt documentation,
  `Linux-PAM-1.7.3-docs.tar.xz`, comes from
  `anduin.linuxfromscratch.org`: BLFS makes that tarball itself, and
  upstream publishes none.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/linux-pam.html#linux-pam

## Build

- Linux-PAM links `libsystemd` for logind support, and systemd is built
  with Linux-PAM, so the toolchain requests `library/systemd` with
  `bootstrap=#true`. Stage 1 has no systemd yet and builds without logind
  support; see docs/bootstrap.md.
- `-D selinux=enabled` (#51): builds `pam_selinux` (sets the SELinux
  context of a session) and `pam_sepermit` (allows or locks out users by
  SELinux user), and makes `pam_unix` and `unix_chkpwd` SELinux-aware.
  No shipped policy uses the two modules; an image with an SELinux policy
  adds them to its service files. `pam_sepermit` reads `sepermit.conf`
  from `/etc/security`, falling back to the vendor copy in
  `/usr/share/pam/security`, and keeps locks in `/var/run/sepermit`,
  which `linux-pam.conf` creates as `/run/sepermit`. Both builds, the
  installed one and the test one, enable it.
- `-Ddocs=disabled`: as the book does, the manual pages and HTML
  documentation come from BLFS's docs tarball, unpacked into `$DESTDIR`.
- The script writes the book's `/etc/pam.d/system-account`,
  `system-session` (with the systemd additions) and a deny-all `other`.
  `system-auth` and `system-password` are left to `system/libcap-pam` and
  `library/libpwquality`, which ship the complete final policies, as in
  canopa-linux's PAM transition.
- `system-session` also carries the session modules that services used to
  list themselves (#31): `pam_keyinit.so force revoke` (a fresh session
  keyring, as Fedora's shared stack has it), `pam_limits` and `pam_env`,
  ahead of `pam_unix`, `pam_loginuid` and `pam_systemd`, in the order
  `login` and `greetd` had them. Services that include `system-session`
  do not repeat them. No `pam_umask` (`login.defs` and the shell set the
  umask) and no `pam_systemd_home` (homed is off by preset).
- `pam_faillock` (used by `system-auth`) reads `/etc/security/faillock.conf`
  and falls back to the vendor copy, `/usr/share/pam/security/faillock.conf`,
  which is upstream's all-commented file: `deny=3`, `fail_interval=900`,
  `unlock_time=600`, root exempt. No `/etc` copy ships; an administrator
  who wants other values creates one. The same holds for `limits.conf`,
  `pam_env.conf`, `access.conf` and the other module files: Linux-PAM's
  default vendor directory is `/usr/share/pam`, and libpam also reads
  service files from `/usr/share/pam/pam.d` and `/usr/lib/pam.d` after
  `/etc/pam.d`.
- `usr/lib/tmpfiles.d/linux-pam.conf` creates `/run/faillock`, pam_faillock's
  tally directory (`/var/run/faillock`, the default `dir`). The module
  creates it itself when it records a failure as root, but not from an
  unprivileged caller such as a screen locker.
- Meson runs with `--buildtype=plain`, so the build gets the tree's
  compiler flags alone (CONTRIBUTING.md, "Compiler flags").
- `unix_chkpwd` is setuid root; the tools manifest sets the mode with an
  explicit `file` action.
- Two packages: `library/linux-pam` (libraries, modules, headers, `/etc`
  configuration, sections 3 and 5 of the manual) and `system/linux-pam`
  (programs, systemd units, section 8 of the manual).

## Tests

The tests read the system PAM policy, and the build root has none. The
book installs a deny-all `/etc/pam.d/other` before running them, but the
root is read-only here. Instead the script configures a second build
tree with `-Dvendordir=/build/test-vendor` (libpam reads the vendor
directory after `/etc/pam.d`), writes the book's deny-all policy there,
and runs `ninja test` in that tree. The installed build keeps the normal
vendor directory.

## Services on the shared stacks

`login`, `su`, `runuser` (system/util-linux-login), `greetd`, `sudo` and
`sudo-rs` list no session modules of their own since #31. Services left
for their next rebuild (a module that runs twice is harmless):

- `apps/sddm`: `sddm` and `sddm-autologin` still have `auth required
  pam_env.so` and `session required pam_limits.so` before `session
  include system-session`. `sddm-greeter` includes no shared stack and
  keeps its `pam_env`.
- `system/systemd`: `systemd-user` lists `pam_env`, `pam_limits` and
  `pam_keyinit` itself.
- `system/open-vm-tools` (`vmtoolsd`) and `apps/canopa` (`canopa-lock`)
  restate nothing; they include the stacks and get `pam_faillock` (and
  `vmtoolsd` the session modules) without a change of their own.
- `apps/swaylock` includes `login` for `auth`, now util-linux's.
- `library/cups` uses `pam_unix` directly, not the shared stacks.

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
- `-Ddocs=disabled`: as the book does, the manual pages and HTML
  documentation come from BLFS's docs tarball, unpacked into `$DESTDIR`.
- The script writes the book's `/etc/pam.d/system-account`,
  `system-session` (with the systemd additions) and a deny-all `other`.
  `system-auth` and `system-password` are left to `system/libcap-pam` and
  `library/libpwquality`, which ship the complete final policies, as in
  canopa-linux's PAM transition.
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

# system/policycoreutils

- Upstream: https://github.com/SELinuxProject/selinux
- Releases: https://github.com/SELinuxProject/selinux/releases
- Source: the per-component release asset, the same release as
  `library/libsepol`.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/policycoreutils

## Build

Every C tool upstream builds: `setfiles`/`restorecon`, `restorecon_xattr`,
`load_policy`, `semodule` (and `genhomedircon`), `setsebool`, `sestatus`,
`secon`, `newrole`, `run_init`/`open_init_pty`, `unsetfiles`, the
`fixfiles` script, and the `pp` policy-package converter in
`/usr/libexec/selinux/hll`. Translations are built with `msgfmt`
(`devel/gettext`). PAM and audit support are on: the Makefiles detect
`pam_appl.h` and `libaudit.h`. `newrole` is not setuid (upstream's
default; the LSPP build would make it setuid root), and it installs
read-only (0555), which CPS cannot strip, so it ships 0755.

`newrole`, `run_init` and `load_policy` compile `$(DESTDIR)` into their
locale directory, so the build runs with `DESTDIR` empty and only the
install uses it.

Configuration in `/etc`, preserved:

- `/etc/pam.d/newrole` and `/etc/pam.d/run_init`: upstream's files
  include `system-auth` for every type, Fedora's layout. Here
  `system-auth` (`system/libcap-pam`) holds only auth rules, so the script
  writes the BLFS layout: `system-auth`, `system-account`,
  `system-password` (`system/libpwquality-tools`) and `system-session`.
- `/etc/sestatus.conf`: sestatus reads it only from `/etc` (a vendor
  directory needs libeconf, which is not packaged).

Policy stays modular: this package ships no policy, no
`/etc/selinux/config`, and nothing that loads a policy at boot. Without a
policy and `/etc/selinux/config`, libselinux reports SELinux disabled and
the tools report so.

### Python tools

`semanage`, `audit2allow`, `audit2why`, `chcat`, `sepolicy` and
`sepolgen` are not packaged. They live in the separate selinux-python
release and need the SWIG-generated Python bindings of libselinux and
libsemanage, and `semanage` and `sepolicy` also need setools (Cython,
networkx). SWIG is not packaged, and neither is setools, so the tree
ships the C tools only. They cover relabeling, loading a policy,
installing and removing modules (`semodule`, which also accepts CIL
modules carrying file-context, port and user mappings that `semanage`
would otherwise add), booleans and status. Packaging `devel/swig`,
setools and selinux-python is a follow-up for when an image needs
`semanage` or `audit2allow`.

## Tests

Upstream has no test suite for these tools. The script checks that
`sestatus` reports SELinux disabled in the sandbox, which has no
selinuxfs and no `/etc/selinux/config`.

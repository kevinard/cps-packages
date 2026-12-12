# library/audit

- Upstream: https://github.com/linux-audit/audit-userspace
- Releases: https://github.com/linux-audit/audit-userspace/releases (tags)
- Source: GitHub's tag archive, as Arch uses; upstream publishes no
  release tarballs.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/audit

## Build

`autoreconf` first: the tag archive has no `configure`. Configured as Arch
does (systemd, libcap-ng, io_uring and nftables support, the arm and
aarch64 syscall tables, the experimental `audisp-ids` and `audisp-statsd`
plugins), except:

- no Kerberos (`--disable-gssapi-krb5`): krb5 is not packaged;
- no z/OS remote plugin (`--disable-zos-remote`, Arch's
  `audispd-plugins-zos`): it only talks to z/OS mainframes and needs
  OpenLDAP; the script deletes the two man pages `docs/` installs anyway;
- no AppArmor event names: AppArmor is not packaged;
- no Python bindings (Arch's `python-audit`): they need SWIG, not packaged;
- no legacy SysV actions (`--disable-legacy-actions`); Arch deletes them.

Three packages, from Arch's split:

- `library/audit`: libaudit, libauparse, libauplugin, headers, `.pc`, the
  aclocal macro and the man 3 pages. Arch keeps them in `audit`.
- `system/audit`: auditd, auditctl, ausearch, aureport, augenrules,
  aulast, aulastlog, ausyscall, the units, the sample rules in
  `/usr/share/audit-rules`, completions and man pages. `auditd.service` and
  `audit-rules.service` are declared with `preset`.
- `system/audit-plugins` (Arch's `audispd-plugins`): the `audisp-*`
  dispatcher plugins and their configurations.

Configuration in `/etc`: auditd reads `/etc/audit/auditd.conf` and the
plugin configurations in `/etc/audit/plugins.d` (and `audisp-*.conf`,
`ids.conf`) only from `/etc`, so they ship there, preserved, with
upstream's 0640 mode; every plugin ships inactive. Arch instead keeps
factory copies and `C` tmpfiles rules, which this tree's declared tmpfiles
files cannot use. `/etc/audit/rules.d` ships as an empty directory:
`augenrules --load` (run by `audit-rules.service`) fails without it.
Unlike Arch:

- `/etc/libaudit.conf` is not shipped: libaudit's built-in default
  (`failure_action = ignore`) is the file's only setting.
- `audit-stop.rules` goes to `/usr/share/audit-rules` with the other
  samples instead of `/etc/audit`: only a commented-out line of
  `audit-rules.service` uses it.
- The plugin configurations name `/sbin` paths; a `sed` rewrites them to
  `/usr/bin` (Arch carries a patch for the same).

`/run/audit` and `/var/log/audit` come from upstream's tmpfiles file
(`d` rules only), declared with `tmpfiles`.

## Tests

`make check` runs the library, auparse, auplugin and auditd unit tests.
`docs/check-manpages.sh` skips itself: it lints the man pages with
`man --warnings`, and man-db is not in the toolchain. Arch runs no tests.

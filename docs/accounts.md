# Accounts that own packaged files

Manifests name the owner and group of a file, `root` unless they say
otherwise. Each image resolves a name against its own `/etc/passwd` and
`/etc/group`. When a transaction installs a file whose account does not
exist yet, CPS runs the `sysusers.d` files that the transaction installs
before it writes any file. So an account that owns or groups a packaged
file must be created by a `sysusers.d` file in the same package or in a
package it requires. The ID can be dynamic unless something outside CPS
needs a fixed one.

Everything else gets its account from `systemd-sysusers` at boot and never
appears in a manifest:

- accounts that own only state under `/var`, `/run`, or `/etc`, created by
  `tmpfiles.d` rules after the account exists (the common case for daemons);
- groups that udev rules name for device nodes, such as `disk` or `video`.

`tools/lint.sh` rejects a manifest that names an account missing from the
table below.

## Accounts

The table is parsed by `tools/lint.sh`: the first column is the account
name.

| Name | Created by | Owns packaged files in | Notes |
| --- | --- | --- | --- |
| root | every image | every package | ID 0 |
| tty | `system/util-linux` (`util-linux.conf`), `system/systemd` (`basic.conf`) | `system/util-linux` (`wall` and `write` are setgid `tty`) | GID 5: systemd mounts devpts with it |
| messagebus | `system/dbus` (`dbus.conf`) | `system/dbus` launch helper | Dynamic ID |
| polkitd | `system/polkit` (`polkit.conf`) | `system/polkit` (`etc/polkit-1/rules.d` has group `polkitd`) | ID 27, as BLFS assigns it |
| ldap | `system/openldap` (`openldap.conf`) | `system/openldap` (`slapd.conf`, `slapd.ldif`, `slapd.d`) | ID 83, as BLFS assigns it |

## The admin group

`wheel` is the administrators group (#34). `system/systemd`'s
`sysusers.d/basic.conf` creates it with a dynamic GID. Membership grants:

| What | Where it is set |
| --- | --- |
| `sudo` for any command, with the user's password | `system/sudo-rs`: `%wheel ALL=(ALL) ALL` in `/etc/sudoers.d/00-sudo` |
| polkit admin authentication (`unix-group:wheel`) | `library/polkit`: polkit's privileged group defaults to `wheel` for `-Dos_type=lfs` |
| Managing other users | `library/accountsservice`: `-Dadmin_group=wheel` |
| CUPS administration | `library/cups`: `SystemGroup root wheel` |
| Changing system network connections without a password (local sessions) | `library/networkmanager`: `-Dpolkit_noauth_group=wheel` |
| Authorizing Thunderbolt devices without a password (active local sessions) | `system/bolt`: upstream's default privileged group |
| Reading the system journal | `system/systemd`: upstream's tmpfiles.d ACLs |
| SSH login, on hardened servers only members of `wheel` | `system/canopa-server-hardened`: `AllowGroups wheel` in `/etc/ssh/sshd_config.d/40-canopa-hardened.conf` |

Only the cloud first-boot setups add someone to `wheel`: `system/canopa-cloud`
and `system/cloud-init` both create `canopa`, the default user of cloud
servers, who uses `sudo` without a password. Elsewhere no package adds
anyone. The first user must be added to it
when the image is set up, for example with `usermod -aG wheel NAME`, or
the system has no administrator besides `root`.

## Adding an account

1. Ship a `usr/lib/sysusers.d/NAME.conf` that creates the account
   (`u NAME - "Description" /var/lib/NAME`) and declare it with
   `sysusers "NAME.conf"` in the manifest.
2. Name it in the manifest action, as `owner="NAME"` or `group="NAME"`.
3. Add the row here in the same commit.

## ID ranges

| Range | Use |
| --- | --- |
| 0 | `root` |
| 1–99 | Fixed system IDs, such as GID 5 for `tty` |
| 100 | `users` (group only) |
| 101–999 | Dynamic system accounts, allocated by `systemd-sysusers` |
| 1000–60000 | Regular users |
| 65534 | `nobody` / `nogroup` |

The systemd recipe passes these boundaries to Meson (`-Dsystem-uid-max=999`,
`-Dsystem-gid-max=999`, `-Dtty-gid=5`, `-Dusers-gid=100`,
`-Dnobody-user=nobody`, `-Dnobody-group=nobody`), so `sysusers` and this
table cannot drift apart.

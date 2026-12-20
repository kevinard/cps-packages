# system/canopa-server-hardened

The `system/canopa-*` packages compose an installation in three layers:
`system/canopa-base`, a role, and hardware (`system/canopa-server/NOTES.md`).
This role is `system/canopa-server` plus a hardened baseline that targets
ANSSI BP-028 v2.0 ("Recommandations de sécurité relatives à un système
GNU/Linux"), levels Minimal and Intermediary, with a few Enhanced items
(R36, R38, R73). Recommendation numbers below are those of v2.0, as
ComplianceAsCode's `controls/anssi.yml` lists them (#53 quotes older ones).

Files come from the recipe directory, as in `system/canopa-server`. Every
file is this package's own: where a setting lives in another package's
file, the package uses a drop-in, or the setting is listed under Gaps.

## What it ships

| File | Settings | BP-028 |
| --- | --- | --- |
| `usr/lib/systemd/system-preset/50-canopa-server-hardened.preset` | enables `nftables.service`, `auditd.service`, `audit-rules.service`, `chronyd.service`; disables `systemd-timesyncd.service` | R62, R71, R73, R80 |
| `usr/lib/sysctl.d/60-canopa-hardened.conf` | kernel, Yama, IPv4, IPv6 and file system sysctls | R8, R9, R11, R12, R13, R14 |
| `usr/lib/modprobe.d/60-canopa-hardened.conf` | cramfs, hfs, hfsplus, udf, sctp, rds, tipc refused | R58, R80 (attack surface; R10 would block all loading) |
| `etc/nftables.conf` | default-deny inbound, SSH open | R79, R80 |
| `etc/ssh/sshd_config.d/40-canopa-hardened.conf` | `AllowGroups wheel`, `MaxAuthTries 3`, client alive 300 s x 2, no forwarding, `LogLevel VERBOSE` | R33, R63, R79 |
| `etc/sudoers.d/60-canopa-hardened` | `use_pty`, `umask=0077`, `timestamp_timeout=5`, `passwd_tries=3` | R39 |
| `etc/security/faillock.conf` | `deny=3`, 900 s interval and lock, `even_deny_root` | R31 |
| `etc/security/pwquality.conf.d/60-canopa-hardened.conf` | `minlen=15`, `minclass=4`, `enforce_for_root` (see Gaps) | R31, R68 |
| `usr/share/pam/security/limits.d/60-canopa-hardened.conf` | `* hard core 0` | R14 (with `fs.suid_dumpable`) |
| `etc/audit/rules.d/50-canopa-hardened.rules` | audit ruleset, `-e 2` commented | R73 |

The sysctl and modprobe files are vendor configuration in `/usr/lib`;
`60-` sorts after systemd's `50-default.conf`, `50-coredump.conf` and
`50-pid-max.conf`, so the values here win where both set a key
(`kernel.sysrq`, `rp_filter`, `fs.protected_*`, `fs.suid_dumpable`). The
`limits.d` file uses Linux-PAM's vendor directory (`library/linux-pam/NOTES.md`).
The rest must be in `/etc`: `nftables.service`, sshd, sudo-rs, pam_faillock,
libpwquality and augenrules read nothing from `/usr`. Those files are
preserved configuration.

Requires `system/canopa-server`, `system/nftables`, `system/audit`,
`system/chrony` and `system/sudo-rs`. sudo-rs excludes `system/sudo`, so an
image with this role uses sudo-rs.

## Choices

- `kernel.yama.ptrace_scope = 2`: R11 asks for at least 1; #53 picks 2.
  Only processes with `CAP_SYS_PTRACE` may trace, so unprivileged `gdb`
  and `strace` stop working, and so do recipe tests that need
  `syscall:ptrace` (for example `library/wayland`) when this machine is a
  CPS build worker. A build worker sets 1 in `/etc/sysctl.d/90-local.conf`.
- User namespaces are not restricted (no `user.max_user_namespaces = 0`):
  CPS builds and Bubblewrap run unprivileged in user namespaces
  (`docs/maintainer/builds.md` in CPS). BP-028 v2.0 has no recommendation
  about them.
- No `kernel.kexec_load_disabled = 1`. BP-028 does not name it, and it also
  refuses `kexec_file_load` until reboot, which `cps boot handover` uses
  (`docs/client/system.md` in CPS). The UKI command line already sets
  `lockdown=integrity`, under which kexec loads only signed kernels. A
  server that never uses handover can set it locally.
- No `kernel.modules_disabled = 1` (R10, Enhanced): it stops all module
  loading after boot, including drivers for hot-plugged hardware.
- IPv6 stays enabled and hardened (R13): the kernel accepts no router
  advertisements, redirects or autoconfiguration. systemd-networkd does RA,
  SLAAC and DHCPv6 in userspace and writes `accept_ra = 0` on the links it
  manages anyway (`src/network/networkd-sysctl.c`), so this does not change
  networking. `max_addresses` limits only kernel autoconfiguration.
- `rp_filter = 1` (strict), `arp_ignore = 2` and `drop_gratuitous_arp = 1`
  are BP-028's values. They break asymmetric routing, addresses from
  another subnet on an interface, and failover setups that rely on
  gratuitous ARP; such a server overrides them locally.
- `kernel.perf_event_max_sample_rate = 1` and
  `kernel.perf_cpu_time_max_percent = 1` (R9) make `perf` sampling useless.
- sudo-rs: `use_pty` is its default, set explicitly for audits. It always
  resets the environment and ignores `.`, and it has no `requiretty` and no
  `logfile`: commands are logged to the journal. `noexec` is not global, as
  it breaks `sudo -i` and most admin scripts; R41 wants `NOEXEC:` on single
  rules instead. The admin group is `wheel` (R38, docs/accounts.md), from
  sudo-rs's `00-sudo`.
- sshd: the drop-in sorts before `50-canopa.conf` and sshd keeps the first
  value it reads. `AllowGroups` is the exception: each line adds groups,
  so an administrator admits another group in their own drop-in. The
  first user must be in `wheel` to log in at all.
- Audit rules: one file, in upstream's numbering (`50` is "server specific
  rules", `usr/share/audit-rules/README-rules`). augenrules reads only
  `/etc/audit/rules.d` and moves `-D`, `-b`, `-f` and `-e` to their places
  itself. A 32-bit catch-all (upstream's `21-no32bit.rules`) replaces
  32-bit copies of every rule. User actions are filtered on
  `auid>=1000`; module loading, kexec, mounts, ptrace and privilege changes
  are logged for everyone. BP-028's sample also logs `prctl`, which every
  service start calls; that rule is left out. `adjtimex` is logged only for
  users, because chronyd calls it constantly. `-e 2` stays commented: with
  it, rule changes need a reboot.
- Firewall: `/etc/nftables.conf` replaces only its own `inet canopa` table
  (`destroy table` first, in one transaction), so tables that
  systemd-networkd or container tools create survive a reload. It accepts
  loopback, established and related traffic, ICMP and ICMPv6 errors,
  rate-limited ping, neighbour discovery and router advertisements with hop
  limit 255, MLD from link-local addresses, DHCPv6 replies from link-local
  port 547 (the request goes to a multicast address, so conntrack does not
  pair the reply), DHCPv4 replies, and TCP 22. Forwarding is dropped.
- Time: `system/chrony` (#49) replaces systemd-timesyncd. Audit records
  need trustworthy time to be correlated (R71).

## Remote logs

Off-host log shipping over mTLS (#50, `system/rsyslog` with
`rsyslog.service`) is not required here. Once it is packaged, an
administrator enables `rsyslog.service` and configures `omfwd` with a TLS
stream driver in x509/name authentication mode and a client certificate;
`system/rsyslog/NOTES.md` will hold the setup. auditd's records reach
syslog only through the `syslog` plugin of `system/audit-plugins`.

## Disk layout

BP-028 R28 wants separate file systems for `/home`, `/var/tmp`, `/var/log`
and `/var/log/audit`, mounted `nodev,nosuid,noexec`. `cps image disk`
creates extra Btrfs subvolumes since kevinard/cps#107, which is in the
pinned CPS: create empty `volume/@home`, `volume/@var-tmp`,
`volume/@var-log` and `volume/@var-log-audit`, pass
`--subvol volume/@home:/home` and so on, and add matching `/etc/fstab`
lines (CPS `docs/setups/disk-image.md`):

```text
PARTUUID=ROOT-PARTUUID  /var            btrfs  subvol=/@var                           0 0
PARTUUID=ROOT-PARTUUID  /var/tmp        btrfs  subvol=/@var-tmp,nodev,nosuid,noexec   0 0
PARTUUID=ROOT-PARTUUID  /var/log        btrfs  subvol=/@var-log,nodev,nosuid,noexec   0 0
PARTUUID=ROOT-PARTUUID  /var/log/audit  btrfs  subvol=/@var-log-audit,nodev,nosuid,noexec 0 0
PARTUUID=ROOT-PARTUUID  /home           btrfs  subvol=/@home,nodev,nosuid,noexec      0 0
```

Parents come before children. `/usr` stays on the writable root: CPS
applies live changes to the running root, so a read-only `/usr` does not
fit. This package changes no image tooling.

## Gaps

Settings this package cannot make without editing another package's file:

- `su` limited to `wheel` (`pam_wheel.so use_uid`): `/etc/pam.d/su` is
  `system/util-linux-login`'s, and PAM has no per-service drop-ins.
- Password strength: `system/libpwquality-tools`'s
  `/etc/pam.d/system-password` passes `minlen=8 minclass=1 ...` to
  pam_pwquality, and module arguments override `pwquality.conf.d`. Only
  `enforce_for_root` takes effect until that stack passes no policy
  arguments. Password history (`pam_pwhistory`, R31) also belongs there.
- umask 027 for login shells (R36): nothing ships `/etc/profile`, so a
  `profile.d` file would never be read, `login.defs`'s `UMASK` (022, from
  `system/shadow`) is read by no session tool, and `system-session`
  (`library/linux-pam`) has no `pam_umask`. Needs `pam_umask` in
  `system-session` and `UMASK 027` in `login.defs`.
- `system/nftables` does not declare `preset "nftables.service"`, so CPS
  does not apply this role's preset when installing it on a running
  system; first-boot `preset-all` still does.
- Kernel command line (R8: `slab_nomerge`, `page_alloc.shuffle=1`,
  `mce=0`...) and kernel configuration (`CONFIG_X86_X32_ABI`, whose calls
  the 32-bit audit rule does not see, and `CONFIG_IA32_EMULATION`): #52.

Not covered: R32 idle session timeout (logind's `StopIdleSessionSec`),
R30/R34 account reviews, R50-R57 file permission audits, and the
High-level items (SELinux, #51).

## Tests

The script checks the files with the programs that read them, from the
toolchain: `sshd -G` on a configuration that includes this drop-in and
`50-canopa.conf` must show the hardened values, `visudo -c` must parse the
sudoers drop-in, and `ausyscall x86_64 NAME --exact` must know every
syscall the audit rules name (auditctl stops loading at an unknown one).
`nft -c` cannot run in the sandbox (no netfilter netlink); the ruleset was
checked and loaded twice with `unshare -rn nft -f` when it was written.

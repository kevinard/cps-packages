# system/chrony

- Upstream: https://chrony-project.org/
- Releases: https://chrony-project.org/download.html
- Source: upstream's release directory. The simulation tests also need
  clknetsim, the chrony project's network simulator, from its GitLab
  repository (the GitHub mirror serves the identical archive), at the
  commit Fedora's chrony 4.9 builds with.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/chrony
- Fedora: https://src.fedoraproject.org/rpms/chrony

## Build

Configured as Arch and Fedora do: GnuTLS for the NTS key exchange and
Nettle for hashing and AES-SIV (NTS, RFC 8915), seccomp support
(`--enable-scfilter`), libcap for dropping root, libedit for chronyc,
the `chrony` account for both chronyd and chronyc (`--with-user`,
`--with-chronyc-user`), `/etc/adjtime` and `/run/chrony`, and NTP era 0
(1970 to 2106) so the binary does not depend on the build date. The script
fails if configure dropped NTS, seccomp, privilege dropping, line editing,
command monitoring, reference clocks or RTC support. No MS-SNTP (Samba).

The `chrony` account comes from `sysusers.d` with a dynamic ID; it owns
only `/var/lib/chrony` (drift file, NTS keys and cookies) and
`/run/chrony` (command socket, PID file), which `tmpfiles.d` creates. No
log directory: chronyd logs to the journal unless `log` and `logdir` are
configured.

Units, from upstream's `examples/`, all declared with `preset` and off by
default:

- `chronyd.service`: starts as root and drops to `chrony`, keeping only
  CAP_SYS_TIME and, when the configuration needs them, CAP_NET_BIND_SERVICE
  and CAP_NET_RAW.
- `chronyd-restricted.service`: for clients only (no NTP server, no
  reference clocks or RTC tracking); starts as `chrony` with only
  CAP_SYS_TIME. Shipped as Fedora does.
- `chrony-wait.service`: holds `time-sync.target` until the clock is
  synchronized (`chronyc waitsync`, at most 3 minutes).

The script makes two changes to upstream's units: `/usr/sbin` becomes
`/usr/bin`, and the `EnvironmentFile=-/etc/sysconfig/chronyd` line goes
(the tree has no `/etc/sysconfig`; extra options go in a drop-in that sets
`OPTIONS`). Both chronyd units start with `-F 2`, the seccomp filter that
blocks only a few dangerous calls (fork, exec and the like), as Fedora's
default options do; it rules out `mailonchange`, which needs sendmail
anyway.

chronyd and systemd-timesyncd must not both run. As on Arch and Fedora,
upstream's units say `Conflicts=systemd-timesyncd.service` (and
`ntpd.service`), so starting chronyd stops timesyncd. But upstream's
`90-systemd.preset` enables timesyncd in every role, so a role that
enables `chronyd.service` must also `disable systemd-timesyncd.service`
in its preset, or both are enabled and boot drops one of the conflicting
jobs. `usr/lib/systemd/ntp-units.d/50-chronyd.list` lets timedated
(`timedatectl set-ntp`) manage chronyd, as Fedora ships it.

Configuration: chronyd reads one file, `/etc/chrony.conf` (compiled in,
or `-f`), and fails without it. `confdir` and `sourcedir` can only add
directives and sources, not remove the defaults, so a vendor file in
`/usr` with `/etc` overrides would leave its servers in place. The file
ships in `/etc`, preserved, as on Arch and Fedora. It uses
`pool.ntp.org`, which works everywhere but is unauthenticated, and lists
public NTS servers (Cloudflare, Netnod, PTB, TimeNL) with
`authselectmode require` commented out, for a role or administrator to
switch to. `makestep 1.0 3`, `rtcsync`, the drift file, `ntsdumpdir` and
`leapsectz right/UTC` (system/tzdata builds the `right/` zones) are set.
NTS verifies server certificates against GnuTLS's default trust store
(p11-kit), so the image needs `system/ca-certificates`.

## Tests

`make quickcheck` runs the unit tests (the socket test sends over loopback
UDP and TCP, hence `socket:inet`) and each simulation test once in
clknetsim, as Fedora does, with `CLKNETSIM_RANDOM_SEED=24508` as Fedora
sets it so the results repeat. `make check` repeats each simulation 20
times, which takes over an hour; it passed for the 45 simulations it
reached when tried. clknetsim's driver finds chronyd with `which`, so
`apps/which` is in the toolchain (without it every simulation fails), and
`apps/gnutls` for `certtool`, which the NTS simulation (`139-nts`) needs
to make its certificates. `152-maxtxbuffers` skips itself: it needs a
debug build (`FEAT_DEBUG`). The
system tests (`test/system`) run real chronyd instances and skip
themselves when not run as root, so they do not run in the sandbox.

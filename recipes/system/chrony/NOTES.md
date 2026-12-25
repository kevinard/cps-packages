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
default here; `system/canopa-base` enables the restricted one (#73):

- `chronyd.service`: starts as root and drops to `chrony`, keeping only
  CAP_SYS_TIME and, when the configuration needs them, CAP_NET_BIND_SERVICE
  and CAP_NET_RAW.
- `chronyd-restricted.service`: for clients only (no NTP server, no
  reference clocks or RTC tracking); starts as `chrony` with only
  CAP_SYS_TIME. Shipped as Fedora does. The time client of every role.
- `chrony-wait.service`: holds `time-sync.target` until the clock is
  synchronized (`chronyc waitsync`, at most 3 minutes). It works only with
  `chronyd.service`, which it requires and which conflicts with the
  restricted unit.

The script makes three changes to upstream's units: `/usr/sbin` becomes
`/usr/bin`, and the `EnvironmentFile=-/etc/sysconfig/chronyd` line goes
(the tree has no `/etc/sysconfig`; extra options go in a drop-in that sets
`OPTIONS`), and both daemons get `-s`: when the clock is behind the drift
file's timestamp, chronyd first sets it to that. With a dead RTC battery
the clock could otherwise start before the servers' certificates became
valid, and NTS would fail. Both chronyd units start with `-F 2`, the seccomp filter that
blocks only a few dangerous calls (fork, exec and the like), as Fedora's
default options do; it rules out `mailonchange`, which needs sendmail
anyway.

systemd is built without timesyncd (#73), so chrony is the only time client.
`usr/lib/systemd/ntp-units.d/50-chronyd.list` lets timedated
(`timedatectl set-ntp`) manage it. The restricted unit is listed first:
timedated enables the first one it finds.

`20-chrony-onoffline`, upstream's NetworkManager dispatcher script, tells
chronyd when the network comes and goes, so it polls as soon as a
connection returns, including after resume. There is none for
systemd-networkd: upstream's needs networkd-dispatcher, which is not
packaged. There chronyd usually starts before DHCP finishes, fails to resolve
its servers, and tries again 28 seconds later, so a server's first sync comes
about half a minute after boot. The script that takes NTP servers from DHCP is left out: they are
unauthenticated, and any Wi-Fi network could set the clock.

## Configuration

`/etc/chrony.conf` (preserved) holds the settings, and
`/usr/lib/chrony/sources.d/canopa.sources` the servers: Cloudflare, Netnod
and TimeNL, all with NTS, and all documented by their operators as open to
anyone. PTB (`ptbtime1.ptb.de`) is left out: it publishes no policy on
distributions shipping its servers.

- To use other servers, write `/etc/chrony/sources.d/canopa.sources`.
  chrony reads only the first file of a given name, and `/etc` comes first,
  so it replaces Canopa's list; an empty file removes it. A file with
  another name adds servers.
- `authselectmode prefer`: while any NTS server is configured, reachable or
  not, servers without authentication are ignored, so blocking NTS does not
  downgrade a machine. A list with only plain servers still works.
- `makestep 1 -1` steps the clock whenever it is more than a second off, for
  resume and restored virtual machines. With upstream's example, `1.0 3`, a
  10-minute error took nearly 2 hours to slew away in simulation.
- A network that blocks NTS key exchange (TCP 4460) gives no time at all
  until an administrator replaces the list.
- NTS checks certificates against GnuTLS's default trust store (p11-kit),
  so the image needs `system/ca-certificates`.
- `leapsectz right/UTC` uses the `right/` zones of `system/tzdata`.

To serve time, the restricted unit is not enough. Add `allow` with the
client network to `/etc/chrony.conf`, then:

```sh
systemctl disable --now chronyd-restricted.service
systemctl enable --now chronyd.service
```

`chronyc` needs root with the restricted unit (`sudo chronyc sources`):
chronyd starts without the right to open its command port, 323, and logs a
warning about it. Only the socket in `/run/chrony` is left.

CPS applies presets only to units that are new to a machine. One that ran
timesyncd gets the restricted unit when this package is installed. One that
had `system/canopa-server-hardened` before 4.9-2 keeps `chronyd.service`,
which works but starts as root, until it is switched by hand:

```sh
systemctl disable --now chronyd.service
systemctl enable --now chronyd-restricted.service
```

An edited `/etc/chrony.conf` is preserved and keeps its old servers.

The script has `chronyd -p` parse both files, and expects the three
servers.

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

# system/rsyslog

- Upstream: https://www.rsyslog.com/ (repository: https://github.com/rsyslog/rsyslog)
- Releases: https://github.com/rsyslog/rsyslog/releases
- Source: upstream's download directory, with the identical GitHub release
  asset as a fallback (upstream publishes its sha256 beside it).
- Fedora: https://src.fedoraproject.org/rpms/rsyslog (Arch moved rsyslog
  to the AUR).

## Build

Modules beyond the built-in ones (`imuxsock`, `omfwd`, `omfile`, `imklog`,
`imudp`, `imtcp`):

- `imjournal` (libsystemd), the input the default configuration uses;
- `imfile`, to follow log files such as `/var/log/audit/audit.log`;
- the `ossl` stream driver (OpenSSL) for TLS syslog (RFC 5425);
- `omrelp` and `imrelp` (`library/librelp`, with TLS through OpenSSL);
- libcap-ng, so rsyslogd drops the capabilities it does not need;
- YAML configuration files (libyaml), on by default upstream since 8.2606;
  part of the testbench uses YAML configurations without checking for it;
- `impstats`, which `--enable-testbench` turns on.

Left out: the GnuTLS stream driver (`gtls`; OpenSSL is already in the base
closure, GnuTLS is not), log file encryption
(`--disable-libgcrypt`), the `http_request()` function (`--disable-fmhttp`,
it pulls in libcurl), `impstats-push` (protobuf-c and snappy are not
packaged), and every database, cloud and message-queue output. Fedora
splits `ossl`, `gtls`, `relp` and others into subpackages; here they are
in the one package, since `library/librelp` and OpenSSL are its only
dependencies beyond the base.

`--enable-testbench` also builds `imdiag` (the testbench's control
channel) and `omstdout`; the script deletes both after `make install`.
`omtesting` stays: upstream builds it in every configuration, and
Fedora and Arch ship it too.

Upstream ships no systemd unit. `rsyslog.service` follows Fedora's:
`Type=notify`, `-n -iNONE` (no PID file), the same sandboxing, plus
`ProtectSystem=full`. rsyslog reads the journal through `imjournal`; it does
not take `/dev/log` from journald, so there is no `syslog.socket`
activation and no `syslog.service` alias. The unit is declared with
`preset`; it stays off until a role enables it.

`rsyslogd` reads only `/etc/rsyslog.conf` (or a file named with `-f`), so
the configuration ships there, preserved. The default loads `imjournal`
and writes nothing: journald already stores the logs. Outputs go in
`/etc/rsyslog.d/*.conf`. rsyslogd refuses to run with no output at all
(error 2103), so the unit has `ConditionPathExistsGlob=/etc/rsyslog.d/*.conf`:
enabled without a drop-in, it is skipped instead of failing, as
`system/nftables` does without `/etc/nftables.conf`. On its first start
`imjournal` reads the whole journal; afterwards its state file in
`/var/lib/rsyslog` (created by `tmpfiles.d`, as are disk queues there)
lets it resume. During the build `rsyslogd -N1` checks the default
configuration, with a TLS `omfwd` action added, against the installed
modules.

## Forwarding with mutual TLS

A role enables `rsyslog.service` and an administrator adds a drop-in, for
example `/etc/rsyslog.d/50-forward.conf`. Over TLS syslog (RFC 5425):

```
action(type="omfwd" target="logs.example.com" port="6514" protocol="tcp"
       StreamDriver="ossl" StreamDriverMode="1"
       StreamDriverAuthMode="x509/name" StreamDriverPermittedPeers="logs.example.com"
       StreamDriver.CAFile="/etc/rsyslog.d/tls/ca.pem"
       StreamDriver.CertFile="/etc/rsyslog.d/tls/client.pem"
       StreamDriver.KeyFile="/etc/rsyslog.d/tls/client.key"
       queue.type="LinkedList" queue.filename="forward" queue.saveOnShutdown="on"
       queue.maxDiskSpace="1g" action.resumeRetryCount="-1")
```

- `StreamDriverMode="1"` is TLS only; `x509/name` checks the server's
  certificate chain against the CA file and its name against
  `StreamDriverPermittedPeers`.
- The client certificate and key make the session mutual: the collector
  (`imtcp` with `StreamDriver.AuthMode="x509/name"` and
  `PermittedPeer=[...]`) rejects senders without a valid certificate.
- The disk-assisted queue keeps messages in `/var/lib/rsyslog` while the
  collector is unreachable; `resumeRetryCount="-1"` retries forever.
- Keep the key `0600 root`. Only `*.conf` files are read, so the
  certificates can sit in `/etc/rsyslog.d/tls`.

RELP over TLS adds application-level acknowledgement, so a dropped
connection loses no messages in flight:

```
module(load="omrelp")
action(type="omrelp" target="logs.example.com" port="2514"
       tls="on" tls.authMode="name" tls.permittedPeer=["logs.example.com"]
       tls.caCert="/etc/rsyslog.d/tls/ca.pem"
       tls.myCert="/etc/rsyslog.d/tls/client.pem"
       tls.myPrivKey="/etc/rsyslog.d/tls/client.key"
       queue.type="LinkedList" queue.filename="forward-relp" queue.saveOnShutdown="on"
       action.resumeRetryCount="-1")
```

librelp is built with OpenSSL only, so `tls.tlslib` needs no setting.
A collector built from this package (`imrelp`) accepts at most 500 RELP
sessions: librelp 2.0's new default, which imrelp in 8.2612 does not
change.

### journald

`imjournal` reads every journal entry, the kernel's included, with its
structured fields. Nothing in `journald.conf` needs to change
(`ForwardToSyslog=` stays off).

### auditd

`system/audit-plugins` ships `audisp-syslog`, inactive, in
`/etc/audit/plugins.d/syslog.conf`. Setting `active = yes` sends each
audit event through syslog(3) to `/dev/log`, which journald owns, so
`imjournal` reads and forwards it like any other entry. The `args` line
takes a priority and a facility (for example `LOG_INFO LOG_LOCAL6`, which
a forwarding rule can match on). As `audisp-syslog(8)` advises for
aggregation, set `name_format = hostname` (or `fqd`) and
`log_format = ENRICHED` in `/etc/audit/auditd.conf`. Events that take this
path are subject to journald's rate limit; following
`/var/log/audit/audit.log` with `imfile` avoids that and needs no plugin.

`audisp-remote`, audit's own remote protocol, is not an alternative here:
`library/audit` is built without Kerberos, so it has neither encryption
nor authentication.

## systemd-journal-upload instead

`system/systemd` (262.2) leaves the remote journal off. Enabling
`systemd-journal-upload` alone is not possible with its meson options:

- `-Dremote=enabled` fails unless both libcurl and libmicrohttpd are found
  (`meson.build`, the `remote` feature check), even though upload itself
  only uses libcurl;
- `-Dremote=auto` is turned into `disabled` by the recipe's
  `-Dauto_features=disabled`.

So it takes a `library/libmicrohttpd` recipe in systemd's toolchain and
`-Dremote=enabled -Dmicrohttpd=enabled` (`-Dlibcurl=enabled` is already
on; `-Dgnutls=enabled` is needed only for HTTPS in `systemd-journal-remote`
and `systemd-journal-gatewayd`). systemd 262 `dlopen()`s libcurl,
libmicrohttpd and GnuTLS (it compiles against their headers only), so none
of them becomes a `require` of `system/systemd`. The build would add
`systemd-journal-upload`, `systemd-journal-remote` and
`systemd-journal-gatewayd` with their units, sockets, man pages and the
`systemd-journal-remote` sysusers account. To the staged closure it adds
only `library/libmicrohttpd`: curl and GnuTLS are already in it. An image
that uploads must also install `library/curl` (and its nghttp2, libpsl
and libidn2), since nothing requires it. Upload speaks HTTPS with
`--key`, `--cert` and `--trust` for mutual TLS, but only to a
`systemd-journal-remote` collector, not to a syslog SIEM.

## Tests

`make check` runs upstream's testbench (`--enable-testbench`) for the
modules built, about 1100 tests, over loopback TCP and UDP
(`socket:inet`). The toolchain adds what the testbench runs: Python (it
waits for listeners and checks output with it), `ps` from
`system/procps-ng` (without it every test decides rsyslogd died at
startup) and the `openssl` command. About 60 tests skip themselves for a
tool or service the build lacks (logrotate, valgrind, Kafka, databases)
or because they need root. A failing run prints `tests/test-suite.log`.

Skipped by the script (`exit 77`):

- `imrelp-manyconn.sh` opens 2000 RELP sessions; librelp 2.0 accepts at
  most 500 per server, and imrelp does not raise the limit.
- `queue-benchmark-throughput-local.sh` runs under `set -e`, and the
  testbench's `ulimit -c unlimited` fails in the sandbox, whose hard core
  size limit is 0, so the test exits before it starts. The benchmark
  harness it wraps passes when run on its own.

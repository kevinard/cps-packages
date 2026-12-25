# system/openssh

- Upstream: https://www.openssh.com/
- Releases: https://ftp.openbsd.org/pub/OpenBSD/OpenSSH/portable/
- Source: OpenBSD's portable OpenSSH directory, from `cdn.openbsd.org`
  first (byte-identical) because `ftp.openbsd.org` failed its TLS
  handshake with curl.
- Source: BLFS's systemd units tarball (`blfs-systemd-units-20251204`)
  from linuxfromscratch.org, for `sshd.service` and its socket-activated
  variant.
- Book: BLFS 13.1-systemd, chapter 4 (OpenSSH). The header names no
  page. The version is the fixed release for LFS advisories sa-13.1-057
  and sa-13.1-107.

## Build

- `--with-pam --with-security-key-builtin --with-libedit` (#30), as Arch,
  Fedora and Ubuntu build. PAM gives SSH logins their account checks and
  a logind session (`pam_systemd`, `pam_limits`, `pam_loginuid`).
  Built-in FIDO2 support (libfido2) makes `ed25519-sk` and `ecdsa-sk`
  keys work without a `SecurityKeyProvider` library. libedit gives `sftp`
  line editing and history.
- `--with-selinux` (#51), as Fedora builds: `sshd` gives a login the
  SELinux context its user maps to, and labels the files and sockets it
  creates. Without a loaded policy libselinux reports SELinux disabled,
  and `sshd` behaves as before. The script checks that `config.h`
  defines `WITH_SELINUX`.
- `--disable-lastlog`, `--disable-utmp`, `--disable-wtmp` and their
  variants (#72): `sshd` writes no login records of its own. logind keeps
  the sessions, and `pam_lastlog2` and `pam_wtmpdb` in `/etc/pam.d/sshd` the
  last login and the history (`library/wtmpdb/NOTES.md`). `PrintLastLog`
  therefore has no effect.
- `--disable-strip` (#36): otherwise `make install` strips the binaries,
  so CPS finds no symbols or DWARF to split into `debug.symbols`.
- No Kerberos or GSSAPI (#30): `library/mitkrb` is packaged, but only
  enterprise and Active Directory setups need it. Add `--with-kerberos5`
  when one does.
- The book's account and directory setup runs at install time instead:
  `/usr/lib/sysusers.d/openssh.conf` creates the `sys` group (GID 2) and
  the `sshd` privilege separation account (UID and GID 50, as BLFS
  assigns them), and `/usr/lib/tmpfiles.d/openssh.conf` creates
  `/var/lib/sshd`. The manifest declares both and makes `ssh-keysign`
  setuid.
- `make install-nokeys` keeps host keys out of the package. A `sed` adds
  `ExecStartPre=/usr/bin/ssh-keygen -A` to the BLFS units, so each
  machine generates its missing keys when the service first starts.
- `ssh-copy-id` and its manual page are installed from `contrib`.
  Revision 10.6p2-3 fixed the manual page install: 10.6p2-2 shipped a
  regular file at `usr/share/man/man1`, which conflicted with other
  packages' manual page directories and broke solving any toolchain with
  `devel/git`.

## Configuration

- `/etc/ssh/sshd_config` and `/etc/ssh/ssh_config` start with
  `Include /etc/ssh/sshd_config.d/*.conf` and
  `Include /etc/ssh/ssh_config.d/*.conf` (#24). Both programs keep the
  first value they read for most options, so the drop-ins override the
  main files, and a drop-in that sorts earlier overrides a later one. An
  administrator who edits `sshd_config` itself does not override
  `50-canopa.conf`; they add an earlier file, such as
  `10-local.conf`, or edit the drop-in. This is the order Debian, Ubuntu
  and Fedora use.
- `/etc/ssh/sshd_config.d/50-canopa.conf` (preserved) holds Canopa's
  policy: `UsePAM yes`, and key login only with `PermitRootLogin no`,
  `PasswordAuthentication no` and `KbdInteractiveAuthentication no`.
  PAM then runs only the account and session phases. The key-only policy
  came with the canopa-linux import; `PermitRootLogin no` is the book's
  recommendation. Open question (2026-12-03): a remote install needs a
  way to put the first key in place, or a first-boot password login,
  before this policy works for it. Kept as is until the installer settles
  that.
- `/etc/pam.d/sshd` (preserved) uses the `system-*` stacks in the shape
  of `system/greetd`'s file. `pam_nologin` is in the account phase,
  because with key login sshd skips the auth phase.

### Algorithms

No algorithm drop-ins (#24). OpenSSH 10.6p2's defaults (`myproposal.h`;
`sshd -T`, `ssh -G` and `ssh-keygen -A` from this recipe's build show
the same):

- `KexAlgorithms` starts with `mlkem768x25519-sha256`, then
  `sntrup761x25519-sha512`: hybrid post-quantum key exchange first
  already.
- `HostKeyAlgorithms` and `PubkeyAcceptedAlgorithms` accept
  `ssh-mldsa44-ed25519` (and its certificates), last. Upstream moved it
  to the end on purpose ("reenable ssh-mldsa44-ed25519 at a low priority
  position", ChangeLog, September 2026).
- `ssh-keygen -A` and sshd's default `HostKey` list already include
  `ssh_host_mldsa44_ed25519_key`, next to RSA, ECDSA and Ed25519 (built
  whenever the compiler has variable-length arrays, `USE_MLDSA` in
  `defines.h`). Every host gets a hybrid ML-DSA host key without a
  Canopa change, and clients that ask for it can use it; older clients
  pick Ed25519.

Moving ML-DSA ahead of Ed25519 would only matter against an attacker
who can forge signatures during the connection, unlike key exchange,
where recorded traffic can be decrypted later. Canopa follows upstream's
order and revisits it when upstream moves it.
## Tests

`make -j1 tests` runs the regression suite serially: its targets share
key files. sshd runs unprivileged, so the tests need neither the account
nor the privilege separation directory.

## Workarounds

The tests serve and connect on loopback, so the sandbox allows
`socket:inet` and `socket:inet6`.

## Services

The manifest declares `preset` for sshd.service, so CPS applies the
distribution's preset policy when the package is installed. The policy
is default-off (`system/systemd`'s `99-default.preset`); the role and
hardware packages (`system/canopa-*`) enable units.

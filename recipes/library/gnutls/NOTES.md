# library/gnutls

- Upstream: https://www.gnutls.org/
- Releases: https://www.gnupg.org/ftp/gcrypt/gnutls/
- Source: the GnuPG project's FTP directory, where GnuTLS releases are
  published.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/gnutls.html#gnutls

## Build

As the book does, the default trust store is p11-kit
(`--with-default-trust-store-pkcs11='pkcs11:'`). The recipe publishes
`library/gnutls` (the libraries, headers, docs, info, translations and
`/etc/gnutls/config`) and `apps/gnutls` (the tools and section 1 man
pages).

- `--with-leancrypto` (#22), as Arch and Fedora build: leancrypto
  provides ML-KEM and ML-DSA, and with it the hybrid TLS 1.3 groups
  X25519-MLKEM768, SECP256R1-MLKEM768 and SECP384R1-MLKEM1024.
- `--with-system-priority-file=/etc/gnutls/config`. Upstream's default is
  `${sysconfdir}/gnutls/config`, which is `/usr/etc` with `--prefix=/usr`.

## System policy

GnuTLS's `NORMAL` priority has no ML-KEM groups even when they are built
in, and it still allows TLS 1.0 and 1.1. `/etc/gnutls/config` (preserved;
format in the GnuTLS manual, "System-wide configuration of the library")
changes that without patches or Fedora's crypto-policies:

- `[priorities] SYSTEM` defines `@SYSTEM` as `NORMAL` with the three
  hybrid groups first and the classical groups in NORMAL's order after
  them. A client then sends key shares for X25519-MLKEM768 and
  SECP256R1 (one per key type), and falls back to X25519 or SECP256R1
  through a Hello Retry Request.
- `[overrides] default-priority-string = @SYSTEM` gives `@SYSTEM` to
  applications that ask for the default priorities
  (`gnutls_set_default_priority`, a NULL priority string). Applications
  that name `NORMAL` themselves keep NORMAL's groups.
- `[overrides] disabled-version` turns off TLS 1.0, TLS 1.1 and DTLS 1.0
  for every application, whatever priority string it uses.

Checked with GnuTLS 3.8.14 on Arch, which is built the same way: with
the file, `gnutls-cli` with no `--priority` negotiated X25519-MLKEM768
with an OpenSSL server that offered only that group, and X25519 or
SECP256R1 with servers that offered only those; without it, the first
handshake failed.

The file stays in `/etc` rather than `/usr`: GnuTLS reads one file, and
an administrator changes the policy by editing it.

## Tests

`make check` runs the upstream suite, `pqc-hybrid-kx.sh` included, which
needs leancrypto. The suite reads its own `tests/system.prio`, not
`/etc/gnutls/config`, so after installing the script also checks the
shipped file with the installed `gnutls-cli`:
`GNUTLS_SYSTEM_PRIORITY_FAIL_ON_INVALID=1` makes an unknown option fail,
`@SYSTEM` must list the hybrid groups first, and `NORMAL` must list only
TLS 1.3, TLS 1.2 and DTLS 1.2.

The toolchain requests `system/ca-certificates` so the trust store the
tests load exists (commit f640c89).

## Workarounds

The TCP Fast Open test connects on loopback, so the recipe allows
`socket:inet` and `socket:inet6`.

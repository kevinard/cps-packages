# system/ca-certificates

- Upstream: https://www.mozilla.org/projects/security/certs/ (Mozilla's
  CA program; the trust store is NSS's `certdata.txt`)
- Releases: https://github.com/mozilla/nss/commits/HEAD/lib/ckfw/builtins/certdata.txt
- Source: `certdata.txt` from Mozilla's NSS repository on GitHub, at a
  pinned commit (snapshot of 2026-11-16).
- Book: follows BLFS 13.1-systemd's make-ca page, with a pinned snapshot
  in place of the book's download at install time.

## Build

make-ca converts the snapshot into the anchors under `/etc/pki/anchors`
and the bundles. The script first writes the file with a
`# Revision:20261116` line, which gives make-ca a fixed revision label.

## Tests

- The generated `ca-bundle.crt` must hold more than 100 certificates.
- The compromised eMudhra roots (`emSign Root CA - G3`, `- C1`, `emSign
  ECC Root CA - C3`) must be absent, per LFS advisory sa-13.1-085.

## Workarounds

- make-ca writes the anchors into `$DESTDIR`, and p11-kit's `trust`
  extracts the bundles from them. A user PKCS#11 module config in
  `$HOME/.config/pkcs11/modules` points the trust module at
  `$DESTDIR/etc/pki/anchors` instead of the system's `/etc/pki/anchors`.
- `sed` strips `$DESTDIR` from `/etc/pki/anchors.md5sums`.
- p11-kit makes `/etc/ssl/certs` read-only; the script sets it to 0755 to
  match OpenSSL's shared directory.
- `/etc/ssl/cert.pem` links to `../pki/tls/certs/ca-bundle.crt`.

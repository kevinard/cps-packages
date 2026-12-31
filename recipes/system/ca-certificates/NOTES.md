# system/ca-certificates

- Upstream: https://www.mozilla.org/projects/security/certs/ (Mozilla's
  CA program; the trust store is NSS's `certdata.txt`)
- Releases: https://github.com/mozilla/nss/commits/HEAD/lib/ckfw/builtins/certdata.txt
- Source: `certdata.txt` from Mozilla's NSS repository on GitHub, at a
  pinned commit (snapshot of 2026-11-16).
- Book: follows BLFS 13.1-systemd's make-ca page, with a pinned snapshot
  in place of the book's download at install time.

## Build

make-ca converts the snapshot into p11-kit anchors and the bundles in a
scratch directory. The script first writes the file with a
`# Revision:20261116` line, which gives make-ca a fixed revision label.
The package keeps only the anchors, in `/usr/share/pki/anchors`, and
`/etc/ssl/cert.pem`, a link to `../pki/tls/certs/ca-bundle.crt`.

The bundles and `/etc/ssl/certs` come from `system/p11-kit`'s `trust`
trigger, which runs when this package changes (see p11-kit's NOTES). An
earlier revision shipped them under `/etc`, so adding a local CA changed
package files: `cps verify` flagged them and `cps install` refused to
change the running system.

A local CA: `trust anchor --store ca.pem` writes it to `/etc/pki/anchors`
and rebuilds the bundles. `trust anchor --remove` takes it out.

## Tests

- The generated `ca-bundle.crt` must hold more than 100 certificates.
- The compromised eMudhra roots (`emSign Root CA - G3`, `- C1`, `emSign
  ECC Root CA - C3`) must be absent, per LFS advisory sa-13.1-085.

## Workarounds

- make-ca extracts the bundles with p11-kit's `trust`. A user PKCS#11
  module config in `$HOME/.config/pkcs11/modules` points the trust module
  at the scratch anchors instead of the system's trust paths.

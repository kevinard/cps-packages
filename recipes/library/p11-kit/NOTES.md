# library/p11-kit

- Upstream: https://p11-glue.github.io/p11-glue/p11-kit.html and
  https://github.com/p11-glue/p11-kit
- Releases: https://github.com/p11-glue/p11-kit/releases
- Source: the project's GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/p11-kit.html

## Build

- The trust module reads `/etc/pki/anchors`, then
  `/usr/share/pki/anchors` (`-Dtrust_paths`). `system/ca-certificates`
  ships Mozilla's anchors in the second; local ones go in the first,
  which is where `trust anchor --store` writes. `libnssckbi.so` links to
  `p11-kit-trust.so` so NSS uses the shared trust store. `library/nss`
  drops its own `libnssckbi.so` for this link.
- `trust-extract-compat` is Canopa's (the book's runs `make-ca -r`, which
  rewrites package files under `/etc`). It extracts the anchors into
  `/etc/ssl/certs`, the bundles in `/etc/pki/tls/certs` and Java's
  `/etc/pki/tls/java/cacerts`, the paths make-ca uses. It is installed as
  `update-ca-certificates`, and `trust anchor` runs it after a change.
- `system/p11-kit`'s `trust` trigger runs it whenever packaged anchors
  change, so those three directories are trigger outputs: `cps verify`
  does not check their contents, and a local anchor does not count as a
  changed package file. The script writes every file in full and leaves
  the directories' own metadata alone, as trigger outputs require. Local
  edits do not fire triggers; `trust anchor` already reruns the script,
  and `cps trigger run system/p11-kit:trust` does too.
- `-Dsystemduserunitdir=/usr/lib/systemd/user` installs the user units
  whether or not the toolchain has systemd's `.pc` file, so every stage
  builds the same package.
- No run-time dependency on `system/make-ca`: canopa-linux dropped it to
  break a build-order cycle (docs/blfs-migration.md), and the script no
  longer needs it.
- Two packages: `library/p11-kit` (libraries, PKCS#11 modules, headers,
  `/etc` configuration, translations, `usr/share/p11-kit`) and
  `system/p11-kit` (`p11-kit`, `trust`, `update-ca-certificates`,
  `usr/libexec` helpers, systemd user units, zsh completion).

## Tests

`ninja test` runs upstream's suite.

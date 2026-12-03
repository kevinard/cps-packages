# library/p11-kit

- Upstream: https://p11-glue.github.io/p11-glue/p11-kit.html and
  https://github.com/p11-glue/p11-kit
- Releases: https://github.com/p11-glue/p11-kit/releases
- Source: the project's GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/p11-kit.html

## Build

- As the book does, `trust/trust-extract-compat` is cut down and made to
  copy local anchor changes and rerun `make-ca -r`; it is installed as
  `update-ca-certificates`. The trust module reads `/etc/pki/anchors`
  (`-Dtrust_paths`), and `libnssckbi.so` links to `p11-kit-trust.so` so
  NSS uses the shared trust store. `library/nss` drops its own
  `libnssckbi.so` for this link.
- `-Dsystemduserunitdir=/usr/lib/systemd/user` installs the user units
  whether or not the toolchain has systemd's `.pc` file, so every stage
  builds the same package.
- The run-time dependency on `system/make-ca` was dropped to break a
  cycle in canopa-linux's build order; images install `system/make-ca`
  explicitly (docs/blfs-migration.md).
- Two packages: `library/p11-kit` (libraries, PKCS#11 modules, headers,
  `/etc` configuration, translations, `usr/share/p11-kit`) and
  `system/p11-kit` (`p11-kit`, `trust`, `update-ca-certificates`,
  `usr/libexec` helpers, systemd user units, zsh completion).

## Tests

`ninja test` runs upstream's suite.

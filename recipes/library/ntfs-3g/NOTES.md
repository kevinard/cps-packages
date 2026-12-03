# library/ntfs-3g

- Upstream: https://github.com/tuxera/ntfs-3g
- Releases: https://github.com/tuxera/ntfs-3g/releases and
  https://download.tuxera.com/opensource/
- Source: Tuxera's open-source download directory.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/ntfs-3g.html#ntfs-3g

The recipe follows the BLFS development book's 2026.9.28, which renamed
the library; its users need a rebuild (docs/blfs-migration.md).

## Build

- `--enable-crypto` builds `ntfsdecrypt`, which needs GnuTLS as well as
  libgcrypt. `--with-fuse=internal` uses the bundled FUSE 2 code.
- The toolchain requests `apps/libgpg-error-tools`: libgcrypt's autoconf
  macro calls `gpgrt-config`, which that package ships.
- As the book does, `mount.ntfs` links to `ntfs-3g`, with a matching
  manual page link.
- Two packages: `library/ntfs-3g` (library, headers, documentation) and
  `system/ntfs-3g` (`ntfs-3g`, `mount.ntfs`, the `ntfsprogs` tools,
  manual pages).

## Tests

None: the book gives no test target.

## Workarounds

`--disable-ldconfig`: the install hook would otherwise run `ldconfig`,
which cannot write `/etc/ld.so.cache` in the sandbox.

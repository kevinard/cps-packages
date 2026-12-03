# system/kmod

- Upstream: https://github.com/kmod-project/kmod
- Releases: https://www.kernel.org/pub/linux/utils/kernel/kmod/
- Source: kernel.org's kmod directory, through cdn.kernel.org.
- Book: LFS 13.1-systemd, section 8.60 (Kmod). The version follows the
  LFS development book (r13.1-42-systemd); see `docs/lfs-migration.md`.

The recipe publishes `library/kmod` (libkmod, headers and `.pc` file) and
`system/kmod` (`kmod` and its tool links).

## Build

Manual pages are off (`-D manpages=false`), as the book does. zlib, xz,
zstd and OpenSSL give compressed and signed module support.

## Tests

Upstream's suite does not run. The script compiles a small object with
two `.modinfo` entries and checks that the new `modinfo` reads its license
and description, without loading anything into the host kernel
(`docs/lfs-migration.md`).

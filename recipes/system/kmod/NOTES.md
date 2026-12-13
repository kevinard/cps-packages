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

## Trigger

`canopa-depmod` is the handler of `system/kmod`'s `depmod` trigger. For
every `usr/lib/modules/RELEASE` with a `modules.order` it runs
`depmod -a RELEASE` and writes the indexes (`modules.dep`,
`modules.alias`, their `.bin` files and the rest), which `system/kernel`
no longer ships, so that a package adding modules under `updates/` or
`extra/` gets them indexed. A directory without `modules.order` loses its
indexes. The trigger watches the kernel's module lists, every module
directory and the depmod configuration; its outputs are under
`usr/lib/modules`, so it is a boot trigger and runs in a staged boot
environment. `system/dracut`'s initramfs trigger watches `modules.dep` and
runs after it. `system/kernel` requires `system/kmod`, since a kernel
without indexes cannot load modules by alias.

## Tests

Upstream's suite does not run. The script compiles a small object with
two `.modinfo` entries and checks that the new `modinfo` reads its license
and description, without loading anything into the host kernel
(`docs/lfs-migration.md`).

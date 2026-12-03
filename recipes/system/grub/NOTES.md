# system/grub

- Upstream: https://www.gnu.org/software/grub/ and
  https://gitlab.freedesktop.org/gnu-grub/grub
- Releases: https://gitlab.freedesktop.org/gnu-grub/grub/-/releases
- Source: the release tarball in the package registry of GRUB's GitLab
  project on gitlab.freedesktop.org (project 26558, `gnu-grub/grub`).
  That is upstream's release location: 2.16 is not on ftp.gnu.org, which
  stops at 2.14.
- Book: LFS 13.1-systemd, section 8.65 (GRUB). The version follows the
  LFS development book (r13.1-42-systemd); see `docs/lfs-migration.md`.

## Build

GRUB is built for UEFI only (`--with-platform=efi --target=x86_64`,
`--disable-efiemu`), not for BIOS as the book's page does. The script
unsets the compiler and linker flags before `configure`, as the book
does, and passes `--disable-werror`. The 2.14 recipe's `sed` that
disabled `--image-base` was dropped with the move to 2.16, as the
development book did.

## Tests

No upstream suite runs. The script builds an x86_64 EFI image with the
new `grub-mkimage` (modules `normal`, `configfile` and `linux`) and checks
it with `grub-file --is-x86_64-efi`, without installing a boot loader.

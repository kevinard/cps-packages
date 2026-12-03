# system/efibootmgr

- Upstream: https://github.com/rhboot/efibootmgr
- Releases: https://github.com/rhboot/efibootmgr/tags
- Source: GitHub's archive of the `18` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/efibootmgr.html#efibootmgr

## Build

`EFIDIR=canopa` sets the default ESP directory (`\EFI\canopa`) that
`efibootmgr` uses when it creates an entry without `-l`; the book uses
`LFS`. The loader name keeps upstream's default, `grubx64.efi`. Canopa
boots with systemd-boot, whose entry `bootctl` creates, so pass `-l` when
adding entries by hand.

## Tests

None: the book states the package has no test suite. canopa-linux checked
the installed CLI by hand; those checks are not part of this recipe.

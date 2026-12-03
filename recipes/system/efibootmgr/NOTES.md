# system/efibootmgr

- Upstream: https://github.com/rhboot/efibootmgr
- Releases: https://github.com/rhboot/efibootmgr/tags
- Source: GitHub's archive of the `18` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/efibootmgr.html#efibootmgr

## Build

`EFIDIR=LFS EFI_LOADER=grubx64.efi` are the book's values: they set the
default ESP directory (`\EFI\LFS`) and loader name that `efibootmgr` uses
when creating an entry without `-l`. The recipe keeps them as recorded.

## Tests

None: the book states the package has no test suite. canopa-linux checked
the installed CLI by hand; those checks are not part of this recipe.

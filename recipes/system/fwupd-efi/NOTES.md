# system/fwupd-efi

- Upstream: https://github.com/fwupd/fwupd-efi
- Releases: https://github.com/fwupd/fwupd-efi/releases
- Source: GitHub release asset.
- Book: not in BLFS.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/fwupd-efi

## Build

Meson against gnu-efi; `fwupdx64.efi` goes to `/usr/libexec/fwupd/efi`,
which `fwupd-efi.pc` tells fwupd. NX compatibility is marked with
python-pefile (genpeimg is not in the tree).

Arch adds distro entries to the binary's SBAT section; this recipe keeps
only upstream's, since the tree has no public package URL to point them
at. The binary is unsigned: on a Secure Boot machine it must be signed
(sbsigntools) or chain-loaded through shim.

## Tests

`meson test` (`fwup-selftest`, built for the host).

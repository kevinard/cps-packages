# system/linux-firmware-intel

- Upstream: https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git
- Releases: https://cdn.kernel.org/pub/linux/kernel/firmware/
- Source: kernel.org's release tarballs.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/linux-firmware

## Build

`make install-zst` compresses every blob with zstd; the kernel needs
`CONFIG_FW_LOADER_COMPRESS_ZSTD` (system/kernel's `canopa.config`).
`make dedup` is not run: it needs rdfind.

This recipe and `system/linux-firmware` install the same release.
This recipe keeps Arch's `linux-firmware-intel` split (e100, hfi1,
i915, intel/, isci, iwlwifi, ixp4xx, qat, xe, */ish) and the other keeps
everything else, so an Intel laptop installs only the intel package. Two
recipes rather than two templates, because collect patterns of one
recipe's templates may not overlap and the rest is 760 top-level entries.
Keep the `intel` list in both scripts identical.

The license texts of the intel firmware are named one by one from the
release's `LICENSES/` directory.

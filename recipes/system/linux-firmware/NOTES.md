# system/linux-firmware

- Upstream: https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git
- Releases: https://cdn.kernel.org/pub/linux/kernel/firmware/
- Source: kernel.org's release tarballs.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/linux-firmware

## Build

`make install-zst` compresses every blob with zstd; the kernel needs
`CONFIG_FW_LOADER_COMPRESS_ZSTD` (system/kernel's `canopa.config`).
`make dedup` is not run: it needs rdfind.

This recipe and `system/linux-firmware-intel` install the same release.
The intel recipe keeps Arch's `linux-firmware-intel` split (e100, hfi1,
i915, intel/, isci, iwlwifi, ixp4xx, qat, xe, */ish) and this one keeps
everything else, so an Intel laptop installs only the intel package. Two
recipes rather than two templates, because collect patterns of one
recipe's templates may not overlap and the rest is 760 top-level entries.
Keep the `intel` list in both scripts identical.

License texts are in the release's `LICENSES/` directory; this package
ships all of them with `WHENCE`. Revision 1 shipped only `WHENCE`, as the
script globbed for them at the top level.

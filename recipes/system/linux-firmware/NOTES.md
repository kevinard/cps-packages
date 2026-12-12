# system/linux-firmware

- Upstream: https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git
- Releases: https://cdn.kernel.org/pub/linux/kernel/firmware/
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/linux-firmware

## Build

A metapackage, as on Arch: it requires Arch's default set of firmware
splits (amd, amdgpu, atheros, broadcom, cirrus, intel, mediatek, nvidia,
other, radeon, realtek, ti) and ships no files. A machine that knows its
hardware installs the splits it needs instead.
`system/linux-firmware-other/NOTES.md` explains the splits; liquidio,
marvell, mellanox, nfp, qcom and qlogic are left out of the default set,
as Arch leaves them out.

The version follows the firmware release the splits are built from.

## History

Up to revision 2 this recipe installed the whole release except Intel's
firmware, which was in `system/linux-firmware-intel`. Revision 1 shipped
only `WHENCE` as a license text. From revision 3 those files are in the
split packages. An upgrade must take the metapackage and the splits in
one transaction, or two packages would own the same files for a moment;
it does, since the metapackage requires the splits.

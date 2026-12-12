# system/linux-firmware-marvell

- Upstream: https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git
- Releases: https://cdn.kernel.org/pub/linux/kernel/firmware/
- Source: kernel.org's release tarballs.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/linux-firmware

## Build

Arch's `linux-firmware-marvell` split: the `keep` line is the glob list
of Arch's `_pick marvell` call, and the license files are the ones Arch
installs in that package. `system/linux-firmware-other/NOTES.md`
explains the splits and the script, which is the same in every split
recipe but for those two lines.

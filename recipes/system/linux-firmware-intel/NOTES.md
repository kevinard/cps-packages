# system/linux-firmware-intel

- Upstream: https://git.kernel.org/pub/scm/linux/kernel/git/firmware/linux-firmware.git
- Releases: https://cdn.kernel.org/pub/linux/kernel/firmware/
- Source: kernel.org's release tarballs.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/linux-firmware

## Build

Arch's `linux-firmware-intel` split: the `keep` line is the glob list
of Arch's `_pick intel` call, and the license files are the ones Arch
installs in that package. `system/linux-firmware-other/NOTES.md`
explains the splits and the script, which is the same in every split
recipe but for those two lines.

The `*/ish` glob also takes the ISH firmware that vendors keep in
`dell/ish`, `HP/ish` and `LENOVO/ish`.

Revision 2 has the same files as revision 1. It moved to the split
recipes' shared script, which compresses only this split's blobs, and
names Apache-2.0 and GPL-2.0-only next to `LicenseRef-linux-firmware`,
as Arch does.

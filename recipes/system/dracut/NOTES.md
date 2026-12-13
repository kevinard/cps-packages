# system/dracut

- Upstream: https://github.com/dracut-ng/dracut-ng
- Releases: https://github.com/dracut-ng/dracut-ng/releases
- Source: GitHub's archive of the `112` tag.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/dracut

Written for this tree as the initramfs generator, in place of Arch's
mkinitcpio, for roots that the kernel cannot mount by itself: LUKS2, the
Plymouth splash, early microcode.

## Build

`--disable-documentation` (the man pages need asciidoctor) and
`--disable-dracut-cpio` (the optional Rust cpio writer). The 70test
module is not installed, as upstream does without `--enable-test`.

## Trigger

`canopa-initramfs` is the handler of the `initramfs` trigger, following
CPS's "Generate an initramfs" pattern: for every
`usr/lib/modules/RELEASE` with a `vmlinuz`, it runs dracut and writes
`usr/lib/modules/RELEASE/initrd`, which `kernel-install` then installs.
It watches the kernel, the modules other packages add (`updates/`,
`extra/`) and `modules.dep`, which `system/kmod`'s depmod trigger
generates, so that trigger runs first. It also watches firmware, dracut,
systemd and udev, the cryptsetup libraries, Plymouth themes, keymaps and
the dracut, crypttab and vconsole configuration.

`50-canopa.conf` (in `/usr/lib/dracut/dracut.conf.d`) makes the image
generic (`hostonly="no"`): CPS prepares images offline and in staged boot
environments, where the running machine is not the target. The root
and its LUKS volume come from the kernel command line (`root=`,
`rd.luks.name=`). zstd compression, early microcode from
`system/intel-ucode` and `system/amd-ucode` (in a generic image dracut
concatenates every file of `amd-ucode/` into `AuthenticAMD.bin`, so those
files stay uncompressed), and `reproducible="yes"`. `/etc/dracut.conf` and
`/etc/dracut.conf.d` are for local settings.

## Tests

None run: dracut's suite boots VMs (`--enable-test`).

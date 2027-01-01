# system/dracut

- Upstream: https://github.com/dracut-ng/dracut-ng
- Releases: https://github.com/dracut-ng/dracut-ng/releases
- Source: GitHub's archive of the `112` tag.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/dracut

Written for this tree as the initramfs generator, in place of Arch's
mkinitcpio, for roots that the kernel cannot mount by itself: LUKS2, the
Plymouth splash, early microcode.

`system/canopa-base` prefers `system/kernel-initrd`, a generic image
prebuilt with this package (#20). Installing `system/dracut` replaces it
with an image generated on the machine, for out-of-tree modules, a
Plymouth theme or host tuning; `system/kernel-initrd` excludes this
package because both own `usr/lib/modules/RELEASE/initrd`.

## Build

`--disable-documentation` (the man pages need asciidoctor) and
`--disable-dracut-cpio`. The 70test module is not installed, as upstream
does without `--enable-test`.

dracut-cpio is the Rust cpio writer behind `enhanced_cpio="yes"` (off by
default). It only saves time when the image is uncompressed and unstripped
and the sources, `--tmpdir` and output share one copy-on-write
filesystem, so the archive can reflink file data. The trigger gives none
of that: Canopa compresses with zstd, `/tmp` in the trigger sandbox is a
private mount, and the handler writes the output with `cat` over an
overlay. It stays disabled, which also keeps `build/rust` and vendored
crates out of the toolchain (#21).

## Trigger

`canopa-initramfs` is the handler of the `initramfs` trigger, following
CPS's "Generate an initramfs" pattern: for every
`usr/lib/modules/RELEASE` with a `vmlinuz`, it runs dracut and writes
`usr/lib/modules/RELEASE/initrd`, which `kernel-install` then installs.
It watches the kernel, the modules other packages add (`updates/`,
`extra/`) and `modules.dep`, which `system/kmod`'s depmod trigger
generates, so that trigger runs first. It also watches firmware, dracut,
systemd and udev, the cryptsetup libraries, Plymouth themes, keymaps
(`usr/share/keymaps`, where `system/kbd` puts them), `mount.composefs`
with its library, and the dracut, crypttab and vconsole configuration.

`50-canopa.conf` (in `/usr/lib/dracut/dracut.conf.d`) makes the image
generic (`hostonly="no"`): CPS prepares images offline and in staged boot
environments, where the running machine is not the target. The root
and its LUKS volume come from the kernel command line (`root=`,
`rd.luks.name=`). zstd compression, early microcode from
`system/intel-ucode` and `system/amd-ucode` (in a generic image dracut
concatenates every file of `amd-ucode/` into `AuthenticAMD.bin`, so those
files stay uncompressed), and `reproducible="yes"`. It also adds what
mounts a [verified `/usr`](https://github.com/kevinard/cps/issues/163):
the `erofs` and `overlay` modules, and `mount.composefs` when
`system/composefs` is installed. They do nothing unless the kernel command
line asks for that mount. `/etc/dracut.conf` and
`/etc/dracut.conf.d` are for local settings.

## Tests

None run: dracut's suite boots VMs (`--enable-test`).

## Host tuning

`canopa-dracut-hostconfig` (in `/usr/bin`, #21) narrows the generic image
to one machine without `hostonly="yes"`, which cannot work in the trigger
sandbox: dracut's hostonly mode reads `/sys`, the mounts and the block
devices, all hidden there. Run as root on the live system, the helper
builds two throwaway images in `/var/tmp` with the system's dracut, one
generic without kernel modules and one `--hostonly`, and writes
`/etc/dracut.conf.d/90-host.conf` from the difference (`--dry-run` prints
it instead). The image stays `hostonly="no"`; the drop-in sets:

- `omit_dracutmodules`: the dracut modules the generic image has and the
  hostonly one does not (LVM, mdraid, network, crypt without LUKS, ...).
  Omissions rather than a `dracutmodules` list, so a module a later
  dracut adds, or a tool installed later, still gets in.
- `filesystems`: the types of `/` and `/usr`, by name, since a
  filesystem built into one kernel can be a module in the next. With it
  set, dracut drops its every-filesystem set.
- `drivers`: the other kernel modules of the hostonly image, in place of
  the generic driver set of the kernel-modules module, without the ones
  dracut adds as dependencies. A directory whose every module is in the
  image is written as `=DIR`, which keeps the list short and takes in
  modules a later kernel adds there.
- `omit_drivers`: when the drm module is in (Plymouth pulls it in), the
  GPU drivers the hostonly image does not have; without hostonly, drm
  adds every one and its firmware. Only modules no other GPU module
  depends on, so a helper library is never dropped from under this
  machine's driver.

The default probe uses dracut's sloppy hostonly mode, which keeps the
generic USB, HID, keyboard, serial and MMC drivers and the TPM2, FIDO2
and PKCS#11 unlock modules. `--minimal` uses strict mode, which drops
them: TPM2, FIDO2 and PKCS#11 unlocking then needs a matching
`/etc/crypttab` entry, as strict mode reads only that.

Early microcode is not narrowed: without hostonly dracut adds every
vendor's. The helper points out the other vendor's microcode when it is
installed; it comes from `system/canopa-hw-generic`, and installing the
machine's own `system/canopa-cpu-*` package instead drops it.

The helper needs root even with `--dry-run`: dracut runs `blkid` on the
block devices to find LUKS and the filesystem types.

### Applying it

CPS triggers do not fire on local edits under `/etc`. Rerun the trigger
to apply the drop-in; the regenerated image is staged like any other boot
change. To check the result first, build a copy outside CPS and list it:

```sh
sudo canopa-dracut-hostconfig --dry-run    # review
sudo canopa-dracut-hostconfig              # write 90-host.conf
sudo dracut --force --kver "$(uname -r)" /var/tmp/initrd-test
lsinitrd /var/tmp/initrd-test | less
sudo cps trigger run system/dracut:initramfs
```

Do not write `/usr/lib/modules/RELEASE/initrd` by hand: it is the
trigger's output, and the boot entry carries the digest CPS recorded
for it. Delete `90-host.conf` to go back to the generic image at the
next trigger run.

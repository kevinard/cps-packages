# system/kernel-initrd

- Upstream: none; written for this tree (#20). The image is built with
  `system/dracut`.

A generic initramfs for `system/kernel`, shipped as
`usr/lib/modules/RELEASE/initrd`. `system/canopa-base` prefers it to
`system/dracut` (`require-any`), so an image installs neither dracut nor
its trigger, and kernel, systemd or firmware updates do not regenerate
the initramfs on the machine. CPS verifies the file against this
package's signed manifest before `kernel-install` and `ukify` use it
(CPS 4836da1).

## Build

The toolchain holds the kernel, dracut and everything dracut picks up
when present on a `system/canopa-base` machine: cryptsetup, LVM with the
thin-provisioning tools, Btrfs, `fsck.fat`, dbus-broker, systemd (through
dracut), the libraries systemd loads with `dlopen()` (libbpf, p11-kit),
kbd, both vendors' microcode and composefs. dracut reads
`50-canopa.conf` from the dracut package, so the image is the one its
trigger builds on such a machine, plus the microcode, `mount.composefs`
and the files for [CD boot](#booting-from-a-cd):
generic (`hostonly="no"`), zstd, early microcode, reproducible. Compared
with the trigger's image on a canopa-base root, the file lists differ only
by those.

Build toolchains run no triggers, so the kernel in the toolchain has no
depmod indexes. The script copies its modules to `/build/kmod`, indexes
them there and bind-mounts the copy over
`/usr/lib/modules/RELEASE`, so dracut and the `modinfo` calls of its
modules see an indexed tree at the usual path (with `--kmoddir` alone,
the dm module's `modinfo dm_mod` fails and its pre-udev hook is left
out). dracut runs as root in a user and mount namespace (`unshare
--map-root-user --mount`), as the trigger runs it as root: `ldconfig -r`
needs `chroot`, and the archive's files belong to root.
`DRACUT_NO_MKNOD` and `DRACUT_NO_XATTR` skip what the namespace cannot do.

Network and remote-root modules are omitted (`network*`,
`systemd-networkd`, NFS, CIFS, iSCSI, NBD, NVMe-oF, FCoE, multipath, live
images, `ssh-client`). Their tools are not in the toolchain anyway; the
omission keeps the image the same if one joins it. No Plymouth: the
splash pulls in `drm` and every GPU driver and its firmware. No other
firmware: the drivers in a generic image that need firmware at probe
load it from the root after the switch.

The script checks that the image holds both microcode files, systemd
with `systemd-cryptsetup`, `lvm`, `btrfs`, `fsck.fat`, the dm pre-udev
hook, what a CD boot needs, and the `dm-crypt` and
`usb-storage` modules (NVMe, SATA and virtio are built in), and no
network boot tools, and prints the dracut modules it used.

## Keyboard layout

The image has every keymap (`system/kbd`, through dracut's `i18n` module;
1.4 MB), because a disk passphrase is typed before the root and its
`/etc/vconsole.conf` can be read. It has no `vconsole.conf` of its own, so
the layout comes from the kernel command line and is US without it:

```text
rd.vconsole.keymap=fr
```

The `rd.` prefix limits it to the initramfs. Without the prefix it would
also override `/etc/vconsole.conf` on the running system. Whoever sets up
the machine adds it to `options` in the `boot-btrfs` block of
`/etc/cps/image.kdl`, next to `rd.luks.name=`.

## Verified /usr

CPS can seal the `/usr` of a boot environment and put the digest of its
index on the signed command line (`verified-usr=#true` in `boot-btrfs`,
[cps#163](https://github.com/kevinard/cps/issues/163)). systemd then mounts
it with `mount.composefs`, which needs the `erofs` and `overlay` modules.
dracut's `50-canopa.conf` adds all three, about 260 KB. Sealing happens on
the machine, which needs `system/erofs-utils`, but not `system/composefs`.

## Booting from a CD

A GPT disk image with an El Torito header (`systemd-repart
--el-torito=yes`) boots from a USB stick and from a CD. A CD has
2048-byte sectors and the image's GPT is written for 512, so the kernel
finds no partitions on it. systemd's udev rules then start
`systemd-loop@.service`, which attaches the CD to a loop device with
512-byte sectors. dracut has no module for that, so the script adds the
unit and `systemd-dissect`, which it runs. The rules only match when the
machine booted from an optical drive, or from a GPT nested in a
partition, so the unit does not run on an installed system.

## Kernel versions

The modules in the image are those of one `system/kernel` build, signed
with the key that build generated, so the package requires that exact
version (`require "system/kernel" version="=..."`), and the toolchain
must hold it. When `system/kernel` changes version, bump this recipe in
the same change: set the required version, the release in `build.kdl`
and the collected path in `package.kdl`. `tools/lint.sh` fails until
they agree. `tools/build.sh` orders this recipe after the kernel, so it
builds against the new one.

Until a matching `system/kernel-initrd` is published, images that have
it cannot move to a new kernel, so the two are published together.

The image is also built against the systemd, cryptsetup, LVM and dracut
in the catalog at the time. Updates to those packages reach it when this
recipe is next rebuilt.

## Replacing it

`system/kernel-initrd` excludes `system/dracut`: both own
`usr/lib/modules/RELEASE/initrd`, one as a file, the other as a trigger
output. Installing dracut replaces the prebuilt image with one generated on the
machine (for out-of-tree modules, a Plymouth theme, a crypttab or
`canopa-dracut-hostconfig`), since this package is an automatic
dependency of `system/canopa-base`. Going back works the same way once
dracut is automatic again; the package's file then takes the place of
the trigger's output (both need CPS aa9c04f):

```sh
sudo cps install system/dracut
sudo cps mark automatic system/dracut
sudo cps install system/kernel-initrd
```

Both directions were tested in a scratch image, with `cps verify
--runtime` clean afterwards.

Existing images that already have dracut keep it: `require-any` keeps
an installed alternative. Upgrading one from `system/canopa-base`
1.0.0-3 was tested: it keeps dracut and does not install this package.

Variants, such as a minimal server image or a desktop one with Plymouth,
would be further packages with the same exclusions, offered as more
`require-any` alternatives or behind a `cap/initramfs` capability.

## Tests

The script checks the image's contents. The 7.3.8-1 image was also
booted in QEMU from a `system/canopa-base` root, through systemd-boot
and a UKI, to `multi-user.target`, both plain and with the root on LUKS2
(`.cache/laptop-vm`'s boot and LUKS smoke scripts, with the release set
to 7.3.8).

The 7.3.11-4 image was booted in QEMU with its kernel under Secure Boot by
CPS's `tests/verified-usr-vm.sh`, from a root with host tools rather than
Canopa's: it mounts a verified `/usr`, and stops when the index does not
match the signed digest.

## License

The image holds files from packages of the toolchain, so the package
installs all their license files under `usr/share/licenses/kernel-initrd/`
(p11-kit, libtasn1 and dosfstools install none), and its expression is
theirs combined, taking a choice already in it where a package offers
one: BSD-3-Clause for libcap and zstd, BSD-2-Clause for less and libbpf,
LGPL-3.0-or-later for libelf, GPL-2.0-or-later for D-Bus, Apache-2.0
for composefs. Recheck it
when the toolchain changes.

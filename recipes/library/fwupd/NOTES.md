# library/fwupd

- Upstream: https://fwupd.org/
- Releases: https://github.com/fwupd/fwupd/releases
- Source: GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/systemd/general/fwupd.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/fwupd

## Build

Meson with Arch's options: supported build, no bundled EFI binary (it comes
from `system/fwupd-efi`, at the same `/usr/libexec/fwupd/efi` default), no
peer-to-peer metadata sharing by default (`p2p_policy=none`; Passim is still
linked). Two packages: `library/fwupd` (libfwupd, GIR, typelib, Vala API,
D-Bus interface) and `system/fwupd` (the daemon and its private libraries
and plugins, fwupdmgr, fwupdtool, units, D-Bus and polkit files, quirks,
remotes, the `fwupd-refresh` account from upstream's sysusers.d file).
`system/fwupd` requires `system/hwdata`: fwupd names USB and PCI vendors
from its `usb.ids` and `pci.ids`, and `meson.build` refuses to configure
without them.

fwupd 2 no longer uses libjcat (JCat support is built into libfwupd), and
its TPM plugin needs tpm2-tss, which is not published yet; it builds without
the plugin until then.

Dropped: the API docs (gi-docgen is not in the tree) and the UEFI capsule
splash images, which render localized text with Pango and the Noto fonts;
capsule updates still work, without the on-screen message.

Meson installs the bash completions only when it finds `bash-completion.pc`,
which no package in the tree ships, so the script installs `fwupdmgr` and
`fwupdtool`'s completions itself, with `@localstatedir@` set to `/var`.

Files moved out of `/etc`: the remote definitions go to
`/usr/share/fwupd/remotes.d` (fwupd reads both; `fwupdmgr enable-remote`
writes its changes under `/var/lib/fwupd`), and `fwupd.conf` and the
bios-settings README, which hold only comments, go to `/usr/share/doc/fwupd`.
The LVFS signing keys (`/etc/pki/fwupd*`) and the GRUB hook
(`/etc/grub.d/35_fwupd`) stay, preserved: fwupd and grub-mkconfig read them
only there. `fwupd-msr.conf` (loads msr at every boot) is dropped, as Arch
does; the installed tests and their `fwupd-tests` remote are not shipped.

## Tests

`meson test` (self tests, umockdev device tests, python-dbusmock tests).
The Python device tests run under `umockdev-wrapper` (`devel/umockdev`),
and the polkit test starts `pkttyagent` (`system/polkit`).

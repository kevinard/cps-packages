# system/usbmuxd

- Upstream: https://libimobiledevice.org/ (repository: https://github.com/libimobiledevice/usbmuxd)
- Releases: https://github.com/libimobiledevice/usbmuxd/releases
- Source: the 1.1.1 release tarball on GitHub (Arch builds the same tag
  from git).
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/usbmuxd

## Patches

`0001-libplist-2.3.patch`: Arch's `libplist-2.3.0.diff`. libplist 2.3
made `plist_format_t` public, which clashes with usbmuxd's own enum.

## Build

Configured as Arch does, with preflight support (libimobiledevice),
the udev rule in `/usr/lib/udev/rules.d` and `usbmuxd.service` in
`/usr/lib/systemd/system`. udev starts the service when an Apple device
appears.

The daemon drops to the `usbmux` account, which `usbmuxd.conf`
(sysusers.d) creates; Arch's file, with a dynamic ID instead of Arch's
fixed 140, since no packaged file is owned by it. The udev rule names
it as the owner of the device node. usbmuxd keeps pairing records in
`/var/lib/lockdown`, which it creates itself.

## Tests

None: usbmuxd has no test suite.

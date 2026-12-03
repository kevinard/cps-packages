# library/libgusb

- Upstream: https://github.com/hughsie/libgusb
- Releases: https://github.com/hughsie/libgusb/releases
- Source: the GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libgusb.html

## Build

API documentation is off (`-D docs=false`). As the book does, the script
makes `contrib/generate-version-script.py` use `packaging.version` instead
of `pkg_resources`, which current setuptools no longer ships; the
toolchain requests `library/python-packaging` for it.

The recipe publishes `library/libgusb` (the library, headers, GIR and Vala
API) and `apps/libgusb-tools` (`gusbcmd`). The library reads
`/usr/share/hwdata/usb.ids` for vendor and product names, so it requires
`system/hwdata`. canopa-linux installed
license files from a reviewed list in its VM; the script now installs the
usual license files from the source tree.

## Tests

Only `gusb-exported-api` and `gusb-umockdev-test` run. `gusb-self-test`
starts a real libusb context, which needs usbfs and a uevent netlink
socket; the sandbox has neither, the same limit that keeps
`library/libusb` from running its suite. The umockdev test covers the
same API against mocked devices, so the toolchain requests
`library/umockdev`.

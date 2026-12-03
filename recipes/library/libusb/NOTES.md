# library/libusb

- Upstream: https://libusb.info/ and https://github.com/libusb/libusb
- Releases: https://github.com/libusb/libusb/releases
- Source: the GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libusb.html

## Tests

None run. Every upstream test starts a libusb context, which needs usbfs
and a uevent netlink socket. The sandbox has neither, and CPS can only
allow route netlink, so the script no longer configures
`--enable-tests-build`. `library/libgusb` hits the same limit.

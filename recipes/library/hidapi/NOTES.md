# library/hidapi

- Upstream: https://github.com/libusb/hidapi
- Releases: https://github.com/libusb/hidapi/releases
- Source: GitHub's archive of the `hidapi-0.15.0` tag, as Arch.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/hidapi

## Build

CMake with both Linux backends: `libhidapi-hidraw` (udev) and
`libhidapi-libusb`.

## Tests

None: upstream's `hidtest` is a demo that needs a HID device.

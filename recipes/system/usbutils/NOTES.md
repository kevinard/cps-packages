# system/usbutils

- Upstream: https://www.kernel.org/pub/linux/utils/usb/usbutils/
- Releases: https://kernel.org/pub/linux/utils/usb/usbutils/
- Source: kernel.org
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/usbutils.html. The version follows the BLFS development book (r13.1-712); see `docs/blfs-migration.md`.

## Build

`system/hwdata` is in the toolchain and is a runtime requirement; it supplies the USB ID database.

## Tests

None run. Upstream's `tests/run` (`brat` scripts) compares the built
tools against installed ones and reads the host's USB devices. It is not
wired into meson and is not run.

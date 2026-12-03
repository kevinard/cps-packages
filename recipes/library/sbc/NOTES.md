# library/sbc

- Upstream: https://www.bluez.org/ and
  https://git.kernel.org/pub/scm/bluetooth/sbc.git
- Releases: https://www.kernel.org/pub/linux/bluetooth/
- Source: kernel.org's Bluetooth directory.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/sbc.html#sbc

The recipe publishes `library/sbc` (libsbc and its headers) and
`apps/sbc` (the tools).

## Build

`--disable-tester` leaves out `sbctester`, which needs libsndfile.

## Tests

None run: the book lists no upstream suite. canopa-linux checked the
installed encoder and decoder by hand; those checks are not part of this
recipe.

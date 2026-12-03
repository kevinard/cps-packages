# library/libevdev

- Upstream: https://gitlab.freedesktop.org/libevdev/libevdev
- Releases: https://www.freedesktop.org/software/libevdev/
- Source: freedesktop.org's libevdev release directory.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7driver.html#libevdev

Version 1.14.0 comes from the BLFS development book (see
docs/blfs-migration.md); canopa-linux built 1.13.6.

## Build

Documentation is disabled and tests enabled, so the toolchain requests
`library/check`. The recipe publishes `library/libevdev` (the library,
headers, section 3 man pages) and `apps/libevdev-tools`
(`libevdev-tweak-device`, `mouse-dpi-tool`, `touchpad-edge-detector` and
their man pages).

## Tests

`ninja test` runs. canopa-linux ran it as root (`run_root_test`); in CPS
it runs as the unprivileged builder.

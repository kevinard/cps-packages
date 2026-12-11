# library/libfido2

- Upstream: https://developers.yubico.com/libfido2/ (repository: https://github.com/Yubico/libfido2)
- Releases: https://developers.yubico.com/libfido2/Releases/
- Source: Yubico's release directory.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libfido2

## Build

CMake with the udev HID backend (`library/systemd` for libudev), no
static library, no examples. Man pages are off: they need mandoc, which
the tree does not package. The udev rules for security keys come from
systemd (`60-fido-id.rules`), as on Arch. `library/libfido2` holds the
library; `apps/libfido2-tools` the `fido2-*` tools.

systemd requests this recipe with `bootstrap=#true` (it dlopens libfido2),
which breaks the cycle through libudev.

## Tests

`ctest` runs the regress tests, which need no device.

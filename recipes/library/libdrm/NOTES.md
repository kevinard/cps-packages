# library/libdrm

- Upstream: https://gitlab.freedesktop.org/mesa/drm
- Releases: https://dri.freedesktop.org/libdrm/
- Source: freedesktop.org's libdrm release directory.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/libdrm.html

## Build

Configured directly with `--prefix=/usr`, `-D udev=true`, and
`-D valgrind=disabled` (dropping the BLFS `devel/xorg-build-config`
dependency while keeping `library/libpciaccess` for PCI enumeration).

libdrm has no license file; its code is MIT. The script installs the
MIT notice from `xf86drm.h` as `usr/share/licenses/libdrm/COPYING`.

`library/cairo` is in the toolchain for the `modetest` cairo test
patterns only. The test programs are not installed, so the package does
not require cairo.

## Tests

`ninja test` runs.

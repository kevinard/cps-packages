# library/libdisplay-info

- Upstream: https://gitlab.freedesktop.org/emersion/libdisplay-info
- Releases: https://gitlab.freedesktop.org/emersion/libdisplay-info/-/releases
- Source: the GitLab release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libdisplay-info.html

## Build

The toolchain requests `system/hwdata`: the build compiles its PNP ID
list into the library, so nothing reads it at run time. The recipe
publishes `library/libdisplay-info` (the library and headers) and
`apps/libdisplay-info-tools` (`di-edid-decode`).

## Version

The tree carries 0.3.0, as Arch does: weston 15 requires
`libdisplay-info < 0.4.0`, and niri's `libdisplay-info-sys` 0.3 crate
does too. The recipe published 0.4.0 before, so the version has epoch 1
(`1:0.3.0-1`). Mesa, wlroots and aquamarine accept either series.

## Tests

`meson test` runs.

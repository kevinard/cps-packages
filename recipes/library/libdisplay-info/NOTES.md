# library/libdisplay-info

- Upstream: https://gitlab.freedesktop.org/emersion/libdisplay-info
- Releases: https://gitlab.freedesktop.org/emersion/libdisplay-info/-/releases
- Source: the GitLab release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libdisplay-info.html

## Build

The toolchain requests `system/hwdata`: the build compiles its PNP ID
list into the library, so nothing reads it at run time. The recipe
publishes `library/libdisplay-info` (the library and headers) and
`apps/libdisplay-info-tools` (`di-edid-decode`). The script makes every
installed directory mode 755; the reason is not recorded.

## Tests

`ninja test` runs.

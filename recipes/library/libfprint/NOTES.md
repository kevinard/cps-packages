# library/libfprint

- Upstream: https://fprint.freedesktop.org/
- Releases: https://gitlab.freedesktop.org/libfprint/libfprint/-/tags
- Source: GitLab tag archive (upstream publishes no release tarball; Arch
  builds the signed tag).
- Book: not in BLFS.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libfprint

## Build

Meson with Arch's options: all drivers, no installed tests. The API docs
are off (gtk-doc is not in the tree). The udev rules and hwdb (device
permissions and autosuspend for supported readers) ship with the library.

## Tests

`meson test`: driver tests replay recorded USB/SPI traffic through
umockdev, plus the virtual-device tests in Python.

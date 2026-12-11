# library/libgphoto2

- Upstream: http://www.gphoto.org/ (repository: https://github.com/gphoto/libgphoto2)
- Releases: https://github.com/gphoto/libgphoto2/releases
- Source: the release tarball on GitHub. It carries the Autotools build;
  Arch builds the git tag with the Meson build, which the tarball does
  not include.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libgphoto2

## Build

`configure` with every camera driver (upstream's default), libexif,
libjpeg, libxml2, libcurl and libtiff. GD (`--with-gdlib=no`) is not in
the tree; it only lets the `ax203` and `st2205` picture-frame drivers
convert images. As Arch: the udev rules
(`40-gphoto.rules`, udev version 201 style) and the hwdb file
(`20-gphoto.hwdb`) are generated with `print-camera-list` from the
installed drivers, and `check-ptp-camera` is removed. Arch's split
`-docs` package (Doxygen HTML) is not built. `gphoto2-config` and
`gphoto2-port-config` are in the `devel` facet.

## Tests

`make check` runs the test programs in `tests/`.

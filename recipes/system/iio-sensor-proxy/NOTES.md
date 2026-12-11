# system/iio-sensor-proxy

- Upstream: https://gitlab.freedesktop.org/hadess/iio-sensor-proxy
- Releases: https://gitlab.freedesktop.org/hadess/iio-sensor-proxy/-/tags
- Source: GitLab tag archive (upstream publishes no release tarball).
- Book: not in BLFS.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/iio-sensor-proxy

## Build

Meson defaults; the D-Bus policy goes to `/usr/share/dbus-1/system.d`.
Qualcomm SSC support is off: it needs libssc, which is not in the tree and
only matters on Qualcomm phones. The D-Bus policy lets the `geoclue` user
read the compass; that account comes with GeoClue.

## Tests

Not run: the suite (`-Dtests=true`) needs python-psutil, which is not in
the tree, besides python-dbusmock and umockdev.

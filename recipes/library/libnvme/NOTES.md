# library/libnvme

- Upstream: https://github.com/linux-nvme/libnvme
- Releases: https://github.com/linux-nvme/libnvme/tags
- Source: GitHub's archive of the `v1.16.2` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libnvme.html

## Build

`-D libdbus=auto` enables the D-Bus support when libdbus is found; the
toolchain requests `library/dbus`.

## Tests

`ninja test` runs.

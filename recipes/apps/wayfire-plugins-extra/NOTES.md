# apps/wayfire-plugins-extra

- Upstream: https://github.com/WayfireWM/wayfire-plugins-extra
- Releases: https://github.com/WayfireWM/wayfire-plugins-extra/releases
- Source: the project's GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/wayfire-plugins-extra.html

## Build

canopa-linux built this through a VM build helper and applied
`glib-main-loop-borrowed-reference.patch`, which existed only in its
VM. The recipe uses plain Meson commands and builds without that patch
(`docs/blfs-migration.md`). After the install, the script checks that
the `autorotate-iio`, `extra-animations` and `glib-main-loop` plugins
were built.

## Tests

None: the release declares no Meson tests.

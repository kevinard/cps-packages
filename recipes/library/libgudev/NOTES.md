# library/libgudev

- Upstream: https://gitlab.gnome.org/GNOME/libgudev
- Releases: https://download.gnome.org/sources/libgudev/
- Source: GNOME's release server.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libgudev.html

## Tests

`ninja test` runs upstream's four test programs (six cases) under
umockdev's preload library and mock sysfs, which work in the sandbox.
They need `library/umockdev` only: each test sets `LD_PRELOAD` itself, so
`umockdev-wrapper` (`devel/umockdev`) is not needed. `test-double`
switches to `fr_FR.UTF-8`, which glibc's package ships.

umockdev builds against libgudev, so the toolchain requests it with
`bootstrap=#true` (see `docs/bootstrap.md`, "Build cycles"): no
build-order edge, and the build takes the previous umockdev. Meson's
`tests` option stays `auto` because stage 1 may have no umockdev, and
then builds without tests; every later stage has it.

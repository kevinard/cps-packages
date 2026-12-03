# library/libinput

- Upstream: https://gitlab.freedesktop.org/libinput/libinput
- Releases: https://gitlab.freedesktop.org/libinput/libinput/-/tags
- Source: GitLab's archive of the `1.32.0` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/x/x7driver.html#libinput

Version 1.32.0 comes from the BLFS development book (see
docs/blfs-migration.md); canopa-linux built 1.31.3.

## Build

The script sources `/etc/profile.d/xorg.sh` from `devel/xorg-build-config`
and checks that `XORG_PREFIX` is `/usr`. Meson runs with the book's
`-D debug-gui=false -D libwacom=false -D udev-dir=/usr/lib/udev`, but
with `-D tests=true`.

The recipe publishes `library/libinput` (the library, headers, device
quirks in `usr/share/libinput`) and `apps/libinput-tools` (the `libinput`
command and its helpers in `usr/libexec`, man pages, zsh completion, and
the `/etc/libinput` directory for local quirks). The Python helpers in
`usr/libexec/libinput` import `yaml`, so the tools package requires
`devel/python` and `library/python-yaml`; the library needs neither.

## Tests

`meson test --no-suite root` runs everything except the `root` suite
(`list-devices`), which needs installed quirks, udev and a seat.
`validate-quirks-files` needs pytest, so the toolchain requests
`library/python-pytest`.

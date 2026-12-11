# library/upower

- Upstream: https://upower.freedesktop.org/ and
  https://gitlab.freedesktop.org/upower/upower
- Releases: https://gitlab.freedesktop.org/upower/upower/-/tags
- Source: GitLab's archive of the `v1.91.5` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/upower.html#upower.
  The version follows the BLFS development book (r13.1-712); see
  `docs/blfs-migration.md`.

The recipe publishes `library/upower` (libupower-glib, headers, GIR and
typelib, D-Bus and polkit files, udev rules, installed tests,
translations) and `system/upower` (the `upower` tool, the daemon in
`/usr/libexec`, the systemd unit, `/etc` configuration and the zsh
completion).

## Build

The API docs and manual pages are off (`-Dgtk-doc=false -Dman=false`);
the reason is not recorded. The install creates `/var/lib/upower`,
which no package may ship; the script checks that `upower.service` has
`StateDirectory=upower`, so systemd creates the directory when the daemon
starts, and removes it.

`library/upower` requires `library/polkit`: `upower-glib.pc` names
`polkit-gobject-1` in `Requires`, though the library does not link it.

## Tests

`ninja test` runs after installation inside `dbus-run-session`, with
`LC_ALL=C` and `MESON_TESTTHREADS=1`, so the toolchain requests
`system/dbus`. It runs the self test and each case of
`src/linux/integration-test.py` as its own test: the cases run upowerd
under `umockdev-wrapper` against a private system bus from
`library/python-dbusmock`, and import `library/python-packaging`.
Meson lists the cases at configure time by importing the script, so
without dbusmock there were none.

canopa-linux ran the suite through a VM-only harness with a private
Python prefix, a pytest observer and a test directory on `/dev/shm`;
none of that is used here.

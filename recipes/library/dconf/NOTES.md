# library/dconf

- Upstream: https://gitlab.gnome.org/GNOME/dconf
- Releases: https://download.gnome.org/sources/dconf/
- Source: GNOME's release server (the tarball includes the gvdb subproject).
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/dconf

## Build

The recipe publishes `library/dconf` (`libdconf`, the GIO module
`libdconfsettings.so` that makes dconf the GSettings backend,
`dconf-service`, its D-Bus and systemd user units, the Vala API) and
`apps/dconf` (the `dconf` command and man pages). `dconf-service` goes with
the library: the GSettings backend needs it to write settings.

Bash completion is off: the tree has no `bash-completion` package, whose
`.pc` file names the install directory. The gtk-doc reference is off.

Arch also ships a pacman hook that runs `dconf update` for system
databases under `/etc/dconf/db`. No Canopa package installs any, so there
is no trigger; add one (output `etc/dconf/db/*`) when a package does.

## Tests

`meson test` runs the suite; the Python test needs `dbus-daemon`, so the
toolchain requests `system/dbus` and `devel/python`.

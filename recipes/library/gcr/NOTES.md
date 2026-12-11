# library/gcr

- Upstream: https://gitlab.gnome.org/GNOME/gcr
- Releases: https://download.gnome.org/sources/gcr/ (3.41)
- Source: GNOME's release server.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/gcr

## Build

The GTK 3 era API (`libgck-1`, `libgcr-base-3`, `libgcr-ui-3`), as Arch
builds it: libgcrypt, the GTK 3 widgets, and `-D ssh_agent=false` because
the ssh agent now comes from library/gcr-4. `meson.build` still calls
`.path()` on its `ssh-add` and `ssh-agent` lookups, which fails when they
are not found, so the toolchain requests `system/openssh` (as Arch's
makedepends do). The gtk-doc reference is off.
The recipe publishes `library/gcr` (libraries, GIR, Vala, translations in
the `gcr` domain) and `apps/gcr` (`gcr-viewer`, `gcr-prompter`, their
desktop entries, D-Bus service, icons and MIME types).

## Tests

`meson test` runs inside `dbus-run-session`. Arch ignores the suite's exit
status because the secure memory tests fail in its containers; here a
failure fails the build.

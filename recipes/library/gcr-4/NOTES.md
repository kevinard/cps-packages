# library/gcr-4

- Upstream: https://gitlab.gnome.org/GNOME/gcr
- Releases: https://download.gnome.org/sources/gcr/ (4.x)
- Source: GNOME's release server.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/gcr-4

## Build

Arch's configuration (`-D crypto=gnutls`) with the GTK 4 viewer; the
gi-docgen reference is off. The recipe publishes `library/gcr-4`
(`libgck-2`, `libgcr-4`, GIR, Vala, translations in the `gcr-4` domain)
and `apps/gcr-4` (`gcr-viewer-gtk4`, `gcr-ssh-agent` with its systemd user
socket and service, `gcr4-ssh-askpass`). The agent wraps OpenSSH's
`ssh-agent`, so `apps/gcr-4` requires `system/openssh`. GnuPG is in the
toolchain because `meson.build` records the `gpg` path.

The GTK 3 API (`gcr-3`, `gck-1`) is library/gcr; both install side by
side.

## Tests

`meson test` runs inside `dbus-run-session`. Arch ignores the suite's exit
status because the secure memory tests fail in its containers; here a
failure fails the build.

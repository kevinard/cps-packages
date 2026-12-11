# apps/xdg-desktop-portal

- Upstream: https://github.com/flatpak/xdg-desktop-portal
- Releases: https://github.com/flatpak/xdg-desktop-portal/releases
- Source: the release tarball attached to the GitHub release (it includes
  the gvdb and libglnx subprojects Arch fetches separately).
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/xdg-desktop-portal

## Build

Arch's configuration, including `--libexecdir=/usr/lib`: the services and
the `xdg-desktop-portal-validate-{icon,sound}` helpers live in `/usr/lib`,
where Canopa's portal wrapper (falling back to `/usr/lib/xdg-desktop-portal`)
and its patched frontend look for them. Differences from Arch:

- `-D flatpak-interfaces=disabled`: Flatpak is not in the tree.
- `-D geoclue=disabled`: GeoClue (sys group) is not published yet; enable
  it with a revision bump when it is, for the Location portal.
- `-D documentation=disabled`: Sphinx is not in the tree. Man pages are
  built with docutils.

PipeWire (screencast and camera portals) and gstreamer-pbutils (sound
validation) are required by upstream; they come from the audio group's
`library/pipewire` and `library/gst-plugins-base`. The icon and sound
validators run inside bubblewrap, so the package requires
`system/bubblewrap`. One package: the portal frontends, document portal,
permission store, D-Bus services and systemd user units.

The desktop-specific backends are separate: apps/xdg-desktop-portal-gtk
and apps/xdg-desktop-portal-gnome.

## Tests

`meson test` runs the pytest suite against python-dbusmock and umockdev.
`XDP_VALIDATE_ICON_INSECURE=1` and `XDP_VALIDATE_SOUND_INSECURE=1` run
the validators without bubblewrap, which cannot create namespaces in the
build sandbox (as Arch does; upstream issue 1589).
The icon validator uses a private shared MIME database and a private
GdkPixbuf loaders cache that names librsvg's loader (the dynamic launcher
test sends an SVG icon; toolchains run no triggers).
The audio tests use `gst-inspect-1.0` and the WAV parser from GStreamer Good.
The USB tests run `umockdev-run`, from `devel/umockdev`.
`test_location.py` is removed from `tests/meson.build` while GeoClue is
disabled: the Location portal is not built, so every test in it fails.
Restore it when enabling GeoClue.
`meson test` runs with `--timeout-multiplier 3`: the notification and
settings tests took 66 s of their 120 s limit in a publishing run and
timed out beside other builds.

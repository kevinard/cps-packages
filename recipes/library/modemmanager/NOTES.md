# library/modemmanager

- Upstream: https://modemmanager.org/ (repository: https://gitlab.freedesktop.org/mobile-broadband/ModemManager)
- Releases: https://gitlab.freedesktop.org/mobile-broadband/ModemManager/-/tags
- Source: GitLab's archive of the `1.24.2` tag; the man pages are
  checked in upstream, so the archive builds as it is.
- Book: https://www.linuxfromscratch.org/blfs/view/systemd/general/ModemManager.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/modemmanager

## Build

The recipe publishes `library/modemmanager` (libmm-glib, its GIR, typelib
and VAPI, headers, the D-Bus interface XML; NetworkManager builds against
it) and `system/modemmanager` (the daemon, plugins, mmcli, the unit, udev
rules, D-Bus policy and polkit actions).

Configured as Arch does (`-Dpolkit=permissive`, VAPI on) except:

- `-Dqrtr=false`: `library/libqmi` is built without QRTR, and ModemManager
  needs libqmi's QRTR API for it. Turn both on together to support
  Qualcomm SoC/PCIe modems.
- `-Dbash_completion=false`: the tree has no bash-completion.
- No gtk-doc manual.
- Arch cherry-picks two upstream fixes made after 1.24.2; they are not
  applied.

## Tests

`meson test` inside `dbus-run-session`: the unit tests and the D-Bus
introspection tests, which use python-dbus and python-gobject.

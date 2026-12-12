# system/thermald

- Upstream: https://github.com/intel/thermal_daemon
- Releases: https://github.com/intel/thermal_daemon/releases
- Source: GitHub tag archive. Two helper tarballs from their upstream release
  locations supply build macros: autoconf-archive (GNU) and gtk-doc (GNOME).
- Book: not in BLFS.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/thermald

## Build

Arch's configure flags (GDBus backend, so no dbus-glib). The tag archive
needs autoreconf (`build/autotools`), and `configure.ac` calls
`AX_CHECK_COMPILE_FLAG` and `GTK_DOC_CHECK`, and `docs/Makefile.am`
includes `gtk-doc.make`, even with the docs off. The recipe extracts just `ax_check_compile_flag.m4`,
`gtk-doc.m4` and `gtk-doc.make` from those tarballs. Drop them once the tree
has autoconf-archive and gtk-doc packages.

`library/polkit` is in the toolchain only because `upower-glib.pc` requires
`polkit-gobject-1` and `library/upower` does not pull it in.

thermald reads `thermald-features.xml` and `thermal-cpu-cdev-order.xml` only
from `/etc/thermald` (and writes its data vault there), so both ship there,
preserved. Without the features file, D-Bus control would default to on,
unlike upstream's shipped setting.

## Tests

None run: `test/` holds scripts that drive a real kernel through a test
module.

## Services

The manifest declares `preset` for thermald.service, so CPS applies the
distribution's preset policy when the package is installed. The policy
is default-off (`system/systemd`'s `99-default.preset`); the role and
hardware packages (`system/canopa-*`) enable units.

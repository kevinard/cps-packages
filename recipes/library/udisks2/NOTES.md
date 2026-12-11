# library/udisks2

- Upstream: https://www.freedesktop.org/wiki/Software/udisks/ (repository: https://github.com/storaged-project/udisks)
- Releases: https://github.com/storaged-project/udisks/releases
- Source: the release asset of the `udisks-2.12.0` tag (`configure` generated).
- Book: https://www.linuxfromscratch.org/blfs/view/systemd/general/udisks2.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/udisks2

## Build

The recipe publishes `library/udisks2` (libudisks2, GIR, typelib,
headers, the D-Bus interface XML that Arch also installs) and
`system/udisks2` (udisksd, udisksctl, umount.udisks2, the btrfs and LVM2
modules, unit, udev rules, D-Bus and polkit files, completions, man
pages). Arch splits the two modules into their own packages; here they
stay with the daemon.

Configured as Arch does (btrfs and LVM2 modules, man pages), with the
upstream libexecdir. The man pages are generated with xsltproc, hence
docbook and the catalog workaround.

`/etc/udisks2/udisks2.conf` and `mount_options.conf.example` are moved to
`/usr/share/doc/udisks2`: udisksd uses built-in defaults without them.
The installed gtk-doc reference belongs to the daemon package's doc facet.
The shipped tmpfiles.d file (`d /run/media`) is declared.

## Tests

`make check` runs `src/tests/udisks-test`. The D-Bus suite
(`make dbus-tests`) needs root and real block devices and is not run.

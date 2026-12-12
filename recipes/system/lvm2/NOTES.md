# system/lvm2

- Upstream: https://sourceware.org/lvm2/ (repository: https://gitlab.com/lvmteam/lvm2)
- Releases: https://sourceware.org/pub/lvm2/
- Source: sourceware's release directory.
- Book: https://www.linuxfromscratch.org/blfs/view/svn/postlfs/lvm2.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/lvm2

## Build

Configured like Arch, with thin and cache volumes
(`--with-thin=internal --with-cache=internal`) and the paths of
`system/thin-provisioning-tools`'s `thin_*` and `cache_*` tools given
explicitly. Unlike Arch, `system/lvm2` does not require that package:
it is written in Rust, and Rust's toolchain reaches lvm2 through
systemd and cryptsetup, so the requirement would close a build cycle.
`system/canopa-base` installs both. The toolchain takes an earlier build
of the tools (`bootstrap=#true`), because configure runs `thin_check -V`
to enable its needs-check flag; without it the build still works, with
that flag off. Revisions before 3 were built with `none`. Run directories are under `/run`; `lvm2.conf` (tmpfiles.d)
creates them, and `make install`'s `/var` and `/run` directories are
removed. `/etc/lvm` (lvm.conf, lvmlocal.conf, profiles) is preserved
configuration, as LVM reads no vendor default from `/usr`.

The recipe publishes `library/device-mapper` (libdevmapper,
libdevmapper-event, dmsetup, dmstats, dmeventd and their udev rules and
units) and `system/lvm2` (everything else).

libudev comes from a bootstrap request of `library/systemd`: systemd
links cryptsetup, which links libdevmapper. Without libudev the script
leaves out `--enable-udev_sync --enable-udev_rules`.

LVM 2.03 has no systemd generator any more (activation is event based),
so `install_systemd_generators` installs nothing and is not run.

## Tests

None run: LVM's suite needs root, loop devices and the device mapper.

## Services

The manifest declares `preset` for lvm2-monitor.service and lvm2-lvmpolld.socket, and dm-event.socket in library/device-mapper, so CPS applies the
distribution's preset policy when the package is installed. The policy
is default-off (`system/systemd`'s `99-default.preset`); the role and
hardware packages (`system/canopa-*`) enable units.

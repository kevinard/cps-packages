# system/lvm2

- Upstream: https://sourceware.org/lvm2/ (repository: https://gitlab.com/lvmteam/lvm2)
- Releases: https://sourceware.org/pub/lvm2/
- Source: sourceware's release directory.
- Book: https://www.linuxfromscratch.org/blfs/view/svn/postlfs/lvm2.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/lvm2

## Build

Configured like Arch, except `--with-thin=none --with-cache=none`: thin
and cache volumes need thin-provisioning-tools, which the tree does not
package. Run directories are under `/run`; `lvm2.conf` (tmpfiles.d)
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

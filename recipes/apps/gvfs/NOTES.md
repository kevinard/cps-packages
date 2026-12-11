# apps/gvfs

- Upstream: https://gitlab.gnome.org/GNOME/gvfs
- Releases: https://download.gnome.org/sources/gvfs/
- Source: GNOME's release tarball.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/gvfs

## Build

Meson with man pages, as Arch, and the same split for the backends the
laptop uses: `apps/gvfs` (daemon, GIO modules, udisks2 volume monitor,
admin, cdda, ftp, http, sftp, trash, network, recent and fuse backends),
`apps/gvfs-afc` (Apple devices; requires `system/usbmuxd`),
`apps/gvfs-dnssd` (DNS-SD and WebDAV; requires `system/avahi`),
`apps/gvfs-gphoto2` (PTP cameras), `apps/gvfs-mtp` (MTP devices) and
`apps/gvfs-smb` (SMB shares via Samba's client library). The
main manifest names its files one by one, because two manifests may not
claim the same path and the backends share directories.
The daemons and volume monitors stay in Meson's default `/usr/libexec`
(Arch moves them to `/usr/lib`).

Disabled: GNOME Online Accounts and OneDrive (`-Dgoa=false
-Donedrive=false`, libgoa and msgraph are in no group's list), NFS
(libnfs, same) and WSDD (the wsdd daemon, in no list). The systemd user-unit and tmpfiles
directories are passed explicitly, so the build needs no `systemd.pc`.

`gvfsd-fuse-tmpfiles.conf` holds only an `x` rule (keep
`/run/user/*/gvfs` from being cleaned), so it is shipped but not
declared with `tmpfiles`; systemd applies it at boot.

At run time `gvfsd-admin` and the unmount dialog use `lsof`
(`apps/lsof`, sys group), and sftp needs `ssh` (`system/openssh`).

## Tests

`meson test` runs what upstream builds without `-Dunit_tests`.

## Workarounds

Meson's post-install step (`glib-compile-schemas`,
`gio-querymodules`) is skipped under `DESTDIR`; the caches are the
installed system's job.

Build toolchains do not run docbook-xml's catalog trigger, so the script
points `XML_CATALOG_FILES` at the installed catalogs for xsltproc's man
pages.

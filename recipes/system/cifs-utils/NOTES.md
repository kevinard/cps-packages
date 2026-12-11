# system/cifs-utils

- Upstream: https://wiki.samba.org/index.php/LinuxCIFS_utils
- Releases: https://download.samba.org/pub/linux-cifs/cifs-utils/
- Source: Samba's release tarball (Arch builds from the signed git tag).
- Book: https://www.linuxfromscratch.org/blfs/view/systemd/basicnet/cifsutils.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/cifs-utils

## Build

Arch's configure flags, with the root programs in `/usr/bin`. Built:
mount.cifs (and mount.smb3), cifs.upcall, cifscreds and its PAM module,
smbinfo and smb2-quota (Python), man pages via rst2man.

Not built: cifs.idmap, getcifsacl, setcifsacl and the idmapwb plugin. They
need Samba's libwbclient, which is not in the tree.

mount.cifs drops privileges with libcap; upstream prefers libcap-ng when it
is installed, and that is not published yet. mount.cifs is not setuid
(Arch makes it setuid for `user` mounts from fstab).

`/etc/request-key.d/cifs.spnego.conf` routes Kerberos key requests to
cifs.upcall; request-key reads handlers only from `/etc`, so it ships there,
preserved.

## Tests

None upstream.

# system/nfs-utils

- Upstream: https://linux-nfs.org/ (repository: git://git.linux-nfs.org/projects/steved/nfs-utils.git)
- Releases: https://www.kernel.org/pub/linux/utils/nfs-utils/
- Source: kernel.org's release directory.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/nfs-utils

## Build

The recipe publishes `system/nfs-utils` (client and server tools, units,
udev rule) and `library/libnfsidmap` (the NFSv4 ID mapping library, its
nsswitch, static, regex and umich_ldap plugins, and `idmapd.conf`), as
Arch publishes nfs-utils and nfsidmap.

Arch's configure options and path edits (mount helpers and daemons in
`/usr/bin`, `nfsrahead` in `/usr/bin` and the request-key and udev rules
pointing there), with these differences:

- `--disable-gss`: `rpc.gssd` needs the GSS-API side of libtirpc
  (`authgss_create_default`), and `library/libtirpc` is built with
  `--disable-gssapi`. Kerberized NFS (`sec=krb5*`) therefore does not
  work yet. Enabling it means rebuilding libtirpc with `library/mitkrb`,
  then adding `library/mitkrb` and `library/e2fsprogs` (libcom_err) here
  and dropping the switch. A Kerberized server also needs gssproxy, which
  the tree does not package.
- `--disable-static`, and libtool archives removed.
- `--with-statduser=rpcuser`: configure otherwise picks the account from
  the build machine's `/etc/passwd`.
- device-mapper is not requested: only `blkmapd` (pNFS block layout,
  disabled here as in Arch) uses it.

`mount.nfs` is setuid root through an explicit `file` action (upstream's
`make install` sets 4711, which CPS does not keep), so users can mount
file systems that fstab marks `user`, as with util-linux's `mount`.

## Configuration

nfs-utils reads `/usr/etc/NAME` before `/etc/NAME`, plus both `NAME.d`
directories. The defaults `nfs.conf`, `nfsmount.conf` and `idmapd.conf`
go to `/usr/etc`; administrators override them in `/etc`. Arch puts them
in `/etc`.

`/etc/request-key.d/id_resolver.conf` is shipped in `/etc` (preserved):
keyutils' request-key reads rules only from `/etc`, and this rule sends
the kernel's NFSv4 ID mapping upcalls to `nfsidmap`.

No `/etc/exports` or `/etc/exports.d`: a server administrator writes
them; `exportfs` only warns when they are missing.

## State

`make install` seeds `/var/lib/nfs`; the script removes it, and
`nfs-utils.conf` (tmpfiles.d) creates the directory, `etab`, `rmtab`,
`rpc_pipefs`, `v4recovery` and statd's `sm`, `sm.bak` and `state`, owned
by `rpcuser` (from `nfs-utils.conf` in sysusers.d, dynamic ID; Arch fixes
it at 34). rpc.statd drops to the owner of its state directory.

## Services

`nfs-client.target`, `nfs-server.service`, `nfsv4-server.service` and
`fsidd.service` declare `preset`. The other units are started by these
or by mount.nfs.

## Python tools

`mountstats`, `nfsiostat`, `nfsdclnts`, `rpcctl`, `nfsdclddb` and
`nfsd-iomode-advisor` are Python scripts; the package does not require
Python, as Arch lists it as optional.

## Tests

`make check` runs `t0003-get-maintainer.sh` (Perl). `t0001` (statd
mon/unmon) skips itself: it needs root and `/dev/log`.

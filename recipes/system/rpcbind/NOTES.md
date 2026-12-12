# system/rpcbind

- Upstream: https://sourceforge.net/projects/rpcbind/ (repository: git://git.linux-nfs.org/projects/steved/rpcbind.git)
- Releases: https://sourceforge.net/projects/rpcbind/files/rpcbind/
- Source: SourceForge's download path.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/rpcbind

## Patches

- `0001-use-iana-service-name-sunrpc.patch`: rpcbind and rpcinfo look up
  port 111 as `rpcbind`, but `system/iana-etc` names it `sunrpc` with no
  alias. Arch's `rpcbind-sunrpc.patch` and `rpcinfo-sunrpc.patch` in one
  file, regenerated so it applies without fuzz. Not upstream.

## Build

Arch's configure options: the daemon runs as `rpc`, keeps warm-start
state in `/var/lib/rpcbind`, and serves remote calls (`--enable-rmtcalls`,
which NIS needs). The script corrects the version in `configure.ac`, which
the 1.3.1 tarball left at 1.2.9, and regenerates `configure`, as Arch does.

Differences from Arch:

- No `/etc/conf.d/rpcbind` and no `systemd_service.diff`, which makes
  the unit require that file. The upstream unit already reads
  `RPCBIND_OPTIONS` from the optional `/etc/rpcbind.conf`,
  `/etc/default/rpcbind` and `/etc/sysconfig/rpcbind`.
- The `rpc` account has a dynamic ID (Arch fixes it at 32). It owns only
  `/var/lib/rpcbind`, which `rpcbind.conf` (tmpfiles.d) creates.

## Services

`rpcbind.service` and `rpcbind.socket` declare `preset`. The NFS units of
`system/nfs-utils` pull in rpcbind for NFSv3 on their own.

## Tests

Upstream has no test suite.

# system/hyperv

- Upstream: https://www.kernel.org/ (`tools/hv` in the kernel tree)
- Releases: follows `system/kernel`: https://cdn.kernel.org/pub/linux/kernel/v6.x/
- Source: the same `linux-6.12.119.tar.xz` as `system/kernel`, from
  cdn.kernel.org. Keep the two at the same release.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/linux-tools
  (the `hyperv` split package)

The Hyper-V guest daemons: `hv_kvp_daemon` (key-value pair exchange with
the host: guest IP, hostname, OS info), `hv_vss_daemon` (freezes
filesystems for host snapshots) and `hv_fcopy_uio_daemon` (Copy-VMFile
from the host; 6.12 replaced `hv_fcopy_daemon` with this UIO version),
plus `lsvmbus`.

## Build

Only `tools/hv`, `tools/build` and `tools/scripts` are extracted; the tools
build needs nothing else from the tree. As Arch does, the KVP helper
scripts go to `/usr/lib/hypervkvpd` (`-DKVP_SCRIPTS_PATH`), and the
script checks that the daemon was built with that path. `make install`
creates an empty `/var/lib`, which is removed: `hv_kvp_daemon` creates
`/var/lib/hyperv` itself.

The units are Arch's: `hv_kvp_daemon.service` and `hv_vss_daemon.service`,
each conditioned on its `/dev/vmbus/` device, both declaring `preset`.
Arch ships no unit for `hv_fcopy_uio_daemon`, and neither does this
package.

`lsvmbus` is a Python script. As in Arch, the package does not require
Python for it.

## Tests

`tools/hv` has no tests.

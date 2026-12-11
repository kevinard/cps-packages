# system/alsa-ucm-conf

- Upstream: https://github.com/alsa-project/alsa-ucm-conf
- Releases: https://www.alsa-project.org/files/pub/lib/
- Source: the ALSA project's release server.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/alsa-ucm-conf

## Build

Copies `ucm2/` to `/usr/share/alsa/ucm2`, as Arch does. alsa-lib reads it
at run time; SOF laptops need it for working mixer controls.

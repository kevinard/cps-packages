# library/alsa-lib

- Upstream: https://www.alsa-project.org/ (repository: https://github.com/alsa-project/alsa-lib)
- Releases: https://www.alsa-project.org/files/pub/lib/
- Source: the ALSA project's release server.
- Book: https://www.linuxfromscratch.org/blfs/view/svn/multimedia/alsa-lib.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/alsa-lib

## Build

`--without-debug --disable-static`, as Arch does. The recipe publishes
`library/alsa-lib` (`libasound`, `libatopology`, headers, the `alsa.conf`
tree under `/usr/share/alsa`) and `apps/alsa-lib` (`aserver`). The library
requires `system/alsa-ucm-conf` and `system/alsa-topology-conf`, which it
reads at run time.

## Tests

`make check` builds and runs the programs in `test/`.

# library/libvpl

- Upstream: https://github.com/intel/libvpl
- Releases: https://github.com/intel/libvpl/releases
- Source: GitHub's archive of the `v2.17.0` tag.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libvpl

## Build

Configured as Arch does, without the examples. The dispatcher loads a
runtime at run time: `library/vpl-gpu-rt` for Tiger Lake and newer Intel
GPUs. `etc/vpl/vars.sh` (an environment script for oneAPI-style installs)
and the two READMEs under `usr/include/vpl/preview/` are removed, as Arch
does.

## Tests

`ctest` runs the dispatcher unit tests against the stub runtimes the
build makes, using the googletest copy bundled in `libvpl/test/ext`.

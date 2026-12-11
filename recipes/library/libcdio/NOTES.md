# library/libcdio

- Upstream: https://www.gnu.org/software/libcdio/ (repository: https://github.com/libcdio/libcdio)
- Releases: https://github.com/libcdio/libcdio/releases
- Source: the GitHub release tarball. Releases after 2.1.0 are no longer
  uploaded to ftp.gnu.org.
- Book: https://www.linuxfromscratch.org/blfs/view/systemd/multimedia/libcdio.html
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libcdio

## Build

Arch's options except `--enable-cpp-progs`: `--disable-cddb` (libcddb is
not in the tree), `--disable-vcd-info` (vcdimager is not either),
`--disable-static`. `--enable-cpp-progs` only adds the C++ example
programs, which are not installed and which fail to link with the
release's Makefiles (Arch regenerates them with `autoreconf`). The
release tarball has the man pages; `make` tries to regenerate them with
help2man, which the tree lacks, ignores the failure and installs the
shipped ones. The recipe publishes `library/libcdio` (`libcdio`,
`libcdio++`, `libiso9660`, `libiso9660++`, `libudf`) and
`apps/libcdio-tools`.

## Tests

`make check` runs the suites in `test/` and `example/`. The tests that
need a CD drive (`gnu_linux`, `mmc_*`, `mmc1`..`mmc3`, `sample4`,
`testisocd`, `check_iso_read.sh`) and those for other systems (`freebsd`,
`osx`, `solaris`, `win32`) skip themselves.

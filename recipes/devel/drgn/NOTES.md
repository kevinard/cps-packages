# devel/drgn

- Upstream: https://github.com/osandov/drgn
- Releases: https://github.com/osandov/drgn/releases
- Source: the PyPI sdist, which upstream publishes for each release and
  which carries the generated `configure`.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/drgn

For live debugging in canopa zones' toolbox image (#119).

## Build

- libkdumpfile, which this tree does not package, is off. drgn still reads
  the running kernel, processes and ELF core dumps, `/proc/vmcore`
  included, but not the compressed dumps that makedumpfile writes.
- libdebuginfod is loaded at run time when `library/libdebuginfod` is
  installed, so the package does not require it.

Debugging a kernel takes its debug symbols: the `debug.symbols` facet of
`system/kernel`.

## Tests

`setup.py test` runs libdrgn's C tests and the Python tests. The tests of
the Linux kernel helpers run only in upstream's VMs, which need network
access and KVM, and skip themselves here.

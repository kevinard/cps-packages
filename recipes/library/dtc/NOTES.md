# library/dtc

- Upstream: https://git.kernel.org/pub/scm/utils/dtc/dtc.git
- Releases: https://kernel.org/pub/software/utils/dtc/
- Source: kernel.org's dtc directory.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/dtc.html#dtc

## Build

The recipe publishes `library/dtc` (`libfdt`, headers and documentation)
and `devel/dtc` (`dtc` and the other tools).

The Python binding is disabled (`-D python=disabled`); it needs SWIG, and
PDF documentation is not generated. The toolchain requests `devel/bison`
and `devel/flex`, which the parser needs.

## Tests

`ninja test` runs the upstream suite after `meson configure -D
werror=false`, as the book does.

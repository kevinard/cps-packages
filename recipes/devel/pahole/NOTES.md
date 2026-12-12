# devel/pahole

- Upstream: https://git.kernel.org/pub/scm/devel/pahole/pahole.git
- Releases: https://fedorapeople.org/~acme/dwarves/ (the maintainer's
  release tarballs, announced on the dwarves list)
- Source: the release tarball, which includes the libbpf submodule.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/pahole

## Build

As Arch: CMake with the embedded libbpf (`LIBBPF_EMBEDDED=ON`), the
version pahole is released and tested with. `system/kernel` requests this
package: its build runs pahole to encode the kernel's DWARF debug
information as BTF. Arch's `ostra-cg` split is not built: the toolchain
has no Python, so CMake leaves `ostra-cg` out.

## Tests

`tests/tests` runs with the build directory first in `PATH`. Tests that
need a vmlinux, bpftool, clang, dwz, git, or a downloaded perf binary skip
themselves; the rest pass.

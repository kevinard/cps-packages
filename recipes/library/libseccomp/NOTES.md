# library/libseccomp

- Upstream: https://github.com/seccomp/libseccomp
- Releases: https://github.com/seccomp/libseccomp/releases
- Source: the GitHub release asset.

This recipe predates the LFS and BLFS imports: it is one of the tree's
first base recipes. canopa-linux's `system/libseccomp` was not imported
because this recipe covers it (docs/blfs-migration.md).

## Build

Only the library is built (`make -C src`), with the Python bindings
disabled, and the script installs the library, its links, the two
headers and `libseccomp.pc` by hand. The toolchain requests
`devel/gperf`, which generates the syscall table (`src/syscalls.perf.c`)
when `make` finds the shipped copy out of date.

The script sets its own `CFLAGS` with `-D_FORTIFY_SOURCE=3` and links
with full RELRO.

## Tests

The upstream suite does not run. Instead the script compiles a small
program against the built library that resolves a syscall name, adds a
rule denying `socket`, exports the filter as PFC and checks that it
mentions `socket`.

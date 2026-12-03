# build/base

- Upstream: none; a metapackage of this tree
- Releases: none; the version changes only with the recipe
- Source: none

`build/minimal` plus GCC, binutils, glibc, the Linux headers and
pkgconf: the toolchain for C and C++. Every other theme requires it.
The recipes of its own runtime closure, the compiler loop, request it
with `bootstrap=#true` (`docs/bootstrap.md`).

The script compiles and runs a threaded C program and a threaded C++17
program with `-flto`, which checks native LTO linking
(`docs/lfs-migration.md`), and uses a Linux header constant to check
the kernel headers.

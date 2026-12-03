# library/libunwind

- Upstream: https://www.nongnu.org/libunwind/ and https://github.com/libunwind/libunwind
- Releases: https://github.com/libunwind/libunwind/releases
- Source: the GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libunwind.html

## Build

`make install` also installs the test suite under
`usr/libexec/libunwind`; the script removes it, so the package needs no
shell tools or binutils at run time.

## Tests

`make check` runs. As the book does, the script first edits
`tests/Gtest-nomalloc.c` (`func.s` to `func.`) so the test builds.

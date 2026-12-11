# devel/gnu-efi

- Upstream: https://github.com/ncroxon/gnu-efi (the SourceForge project
  points here since 4.0)
- Releases: https://github.com/ncroxon/gnu-efi/releases
- Source: GitHub tag archive.
- Book: not in BLFS.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/gnu-efi

## Build

Plain make with `PREFIX=/usr`. A build-time package: static `libefi.a`,
`libgnuefi.a`, `crt0-efi-x86_64.o`, the linker scripts, headers and
`gnu-efi.pc`, used by fwupd-efi and sbsigntools.

## Tests

Not run: `tests/run_tests.sh` boots the test applications in QEMU with
OVMF.

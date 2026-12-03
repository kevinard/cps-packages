# system/elf-runtime

- Upstream: this tree (https://github.com/kevinard/cps-packages)
- Releases: none
- Source: none

An empty compatibility package that requires `system/glibc` and
`system/gcc-libs`. It once repackaged the seed host's ELF runtime; the
source-built runtime replaced that copy, and older images that install
`system/elf-runtime` now get the source-built packages through it. New
manifests should require what they need directly (CONTRIBUTING.md).

## Build

The script does nothing, and `strip #false` turns off stripping.

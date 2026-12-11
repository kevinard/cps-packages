# system/intel-ucode

- Upstream: https://github.com/intel/Intel-Linux-Processor-Microcode-Data-Files
- Releases: https://github.com/intel/Intel-Linux-Processor-Microcode-Data-Files/releases
- Source: GitHub's archive of the `microcode-20261110` tag.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/intel-ucode

## Build

Installs `intel-ucode/*` in `/usr/lib/firmware/intel-ucode`. Arch also
builds an early cpio with iucode-tool; here the initramfs generator
(`system/dracut`, `early_microcode`) assembles it from these files. The
`intel-ucode-with-caveats` files are left out, as on most distributions.

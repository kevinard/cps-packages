# library/libnvme

- Upstream: https://github.com/linux-nvme/libnvme
- Releases: https://github.com/linux-nvme/libnvme/tags
- Source: GitHub's archive of the `v1.16.2` tag.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libnvme

## Build

libnvme 1 stays a library of its own for libblockdev and NetworkManager.
nvme-cli 3 moved libnvme into its own tree as libnvme3 (`libnvme3.so`,
`libnvme3/` headers), which `system/nvme-cli` ships; both install side by
side, as on Arch.

Arch's options, with each auto feature forced on so a missing toolchain
package fails the build: D-Bus, json-c, keyutils (TLS PSKs in the kernel
keyring) and OpenSSL. Differences:

- `-D python=disabled`: the bindings need SWIG, which the tree does not
  package, and nothing here imports them.
- No `-D docs-build=true`: Arch builds the man pages but its `docs`
  option stays `false`, so they are not installed either.
- liburing stays at upstream's default (disabled), as in Arch's build;
  Arch's dependency list names it anyway.

## Tests

`meson test` runs the unit tests.

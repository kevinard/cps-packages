# system/f2fs-tools

- Upstream: https://git.kernel.org/pub/scm/linux/kernel/git/jaegeuk/f2fs-tools.git/about/
- Releases: the repository's tags (https://git.kernel.org/pub/scm/linux/kernel/git/jaegeuk/f2fs-tools.git/refs/tags)
- Source: kernel.org's cgit snapshot of the `1.17.0` tag. Upstream publishes
  no release tarballs; Arch clones the signed tag.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/f2fs-tools

## Build

Arch's configure options: blkid and lz4 support, no lzo2 (Arch does not
link it either) and no SELinux. `--disable-static` drops the static
archives Arch also ships. `libf2fs` and `libf2fs_format` are private to
the tools, so they stay in this package with the header as the `devel`
facet.

## Tests

Upstream has no test suite. The script formats a 256 MiB image file with
the built `mkfs.f2fs` and checks it with `fsck.f2fs -f`.

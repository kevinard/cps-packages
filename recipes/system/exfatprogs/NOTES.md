# system/exfatprogs

- Upstream: https://github.com/exfatprogs/exfatprogs
- Releases: https://github.com/exfatprogs/exfatprogs/releases
- Source: the release tarball on GitHub, which ships a generated `configure`.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/exfatprogs

## Build

Arch's configure options. Arch builds from the tag archive and runs
`autogen.sh`; the release tarball needs no autotools. Arch also copies the
man pages by hand, which `make install` already installs from the release
tarball. Since 1.4.5 the tools link libblkid, so the toolchain requests
`system/util-linux`; Arch's dependency list still names only glibc.

## Tests

`make check` runs the library unit tests. The script then runs
`tests/test_fsck.sh` on image files instead of loop devices: for each
corrupted image of the corpus, the built `fsck.exfat` must detect the
corruption, repair it, and pass a second check. The four
`tests/upcase_table` cases are removed first: they build their image with
`mkfs.exfat` and corrupt it with `xxd`, which only Vim ships, and
`apps/vim` is not published.

# system/lsb-tools

- Upstream: https://github.com/lfs-book/LSB-Tools
- Releases: https://github.com/lfs-book/LSB-Tools/releases
- Source: the `LSB-Tools-0.12.tar.gz` asset of the GitHub release.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/lsb-tools.html#lsb-tools

## Build

LSB-Tools is Python; its Makefile needs `python3`, so the toolchain
requests `devel/python`. As the book does, the script removes
`lsbinstall`, `install_initd` and `remove_initd`, which do not apply to a
systemd system.

## Tests

None: the release Makefile has only build, install and clean targets.
canopa-linux checked `lsb_release` by hand; that check is not part of
this recipe.

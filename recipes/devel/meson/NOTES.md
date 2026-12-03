# devel/meson

- Upstream: https://mesonbuild.com/ (repository: https://github.com/mesonbuild/meson)
- Releases: https://github.com/mesonbuild/meson/releases
- Source: the project's GitHub release asset.
- Book: LFS 13.1-systemd, section 8.59 (`docs/lfs-packages.tsv`)

## Build

Built as a wheel and installed with `pip3 install --ignore-installed`:
the build toolchain may already have Meson, and without the flag pip
would skip the install and leave the package empty (commit f640c89). The
bash and zsh completions are installed as LFS does.

## Tests

The upstream suite does not run, as in LFS. The script only runs
`meson --version` from `$DESTDIR` and checks that `/usr/bin/meson` exists.

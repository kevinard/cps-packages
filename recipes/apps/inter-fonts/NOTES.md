# apps/inter-fonts

- Upstream: https://github.com/rsms/inter
- Releases: https://github.com/rsms/inter/releases
- Source: the project's GitHub release asset.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/inter-font

## Build

Nothing is compiled: the release's top-level `Inter*.ttc` and `Inter*.ttf`
files (the static collection and the variable fonts) go to
`/usr/share/fonts/inter`, as Arch's `inter-font` does. `bsdtar` from
`apps/libarchive-tools` unpacks the zip.

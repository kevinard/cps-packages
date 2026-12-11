# system/sof-firmware

- Upstream: https://www.sofproject.org/ (repository: https://github.com/thesofproject/sof-bin)
- Releases: https://github.com/thesofproject/sof-bin/releases
- Source: the GitHub release asset.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/sof-bin

## Build

Prebuilt, Intel-signed firmware: the script checks the release's own
`sha256sum.txt` and copies `sof*` to `/usr/lib/firmware/intel`, as Arch's
`sof-firmware` does. The `sof-tools` half (sof-logger and friends) is not
packaged.

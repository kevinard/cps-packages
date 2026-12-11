# library/python-pefile

- Upstream: https://github.com/erocarrera/pefile
- Releases: https://github.com/erocarrera/pefile/releases
- Source: GitHub's archive of the `v2024.8.26` tag.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/python-pefile

## Build

A setuptools wheel installed with pip, as the other Python recipes do.
systemd's `ukify` needs it to build unified kernel images.

## Tests

Upstream's tests need a corpus of PE samples that is not in the release
archive, so none run; the script checks that the installed module imports.

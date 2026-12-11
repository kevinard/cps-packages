# library/dav1d

- Upstream: https://code.videolan.org/videolan/dav1d
- Releases: https://downloads.videolan.org/pub/videolan/dav1d/
- Source: VideoLAN's release server; the test vectors are GitLab's archive
  of the matching `dav1d-test-data` tag.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/dav1d

## Build

Meson defaults, as Arch does, without the Doxygen HTML docs (the tree has
no Doxygen). xxhash is not in the tree, so `dav1d --verify` supports only
MD5. The recipe publishes `library/dav1d` and `apps/dav1d` (the `dav1d`
command-line decoder).

## Tests

`meson test` runs the checkasm and unit tests and, with
`-Dtestdata_tests=true`, decodes the whole `dav1d-test-data` corpus and
compares checksums. Nothing is skipped.

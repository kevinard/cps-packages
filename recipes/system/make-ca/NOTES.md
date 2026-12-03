# system/make-ca

- Upstream: https://github.com/lfs-book/make-ca
- Releases: https://github.com/lfs-book/make-ca/tags
- Source: GitHub's archive of the `v1.16.1` tag.
- Book: BLFS 13.1-systemd, chapter 4 (make-ca). The header names no page.

`make-ca` turns Mozilla's `certdata.txt` into the system trust stores.
`system/ca-certificates` runs it at build time on a pinned snapshot.

## Build

A `sed` removes `-t` from the script's `mktemp` call; the reason is not
recorded. The script creates `/etc/ssl/local` for locally added
anchors, which the manifest declares as a directory.

## Tests

None: there is no upstream suite. Generation is checked in
`system/ca-certificates`.

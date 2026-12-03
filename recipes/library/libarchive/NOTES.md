# library/libarchive

- Upstream: https://www.libarchive.org/ and https://github.com/libarchive/libarchive
- Releases: https://github.com/libarchive/libarchive/releases
- Source: the GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libarchive.html

## Build

The recipe publishes `library/libarchive` (the library, headers, man
sections 3 and 5) and `apps/libarchive-tools` (`bsdtar`, `bsdcpio`,
`bsdcat`, `bsdunzip` and their man pages). The script links
`usr/bin/unzip` to `bsdunzip`; the tree has no other `unzip`.

## Tests

`make check` runs. Some tests look up the current user, which needs the
`builder` entry in the build sandbox's `/etc/passwd` (see commit
`7c11aa8`).

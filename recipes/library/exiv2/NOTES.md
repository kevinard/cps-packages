# library/exiv2

- Upstream: https://exiv2.org/ (repository: https://github.com/Exiv2/exiv2)
- Releases: https://github.com/Exiv2/exiv2/tags
- Source: GitHub's archive of the `v0.28.9` tag.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/exiv2.html#exiv2

## Build

Configured as the book does: video and web-ready support, curl, no
samples, no install RPATH. The recipe publishes `library/exiv2` (the
library, headers and license notices) and `apps/exiv2` (the `exiv2` tool
and man pages).

## Tests

`ninja test` runs the upstream suite. canopa-linux's test-source guard
and result review scripts were removed: they read a log that CPS builds
do not write.

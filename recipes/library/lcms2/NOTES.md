# library/lcms2

- Upstream: https://www.littlecms.com/ and https://github.com/mm2/Little-CMS
- Releases: https://github.com/mm2/Little-CMS/releases
- Source: the GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/lcms2.html

## Build

Version 2.20 comes from the BLFS development book (see
docs/blfs-migration.md); canopa-linux built 2.19.1. One package holds the
library and its tools; `library/libjpeg` and `library/tiff` are requested
for the JPEG and TIFF tools.

## Tests

`ninja test` runs.

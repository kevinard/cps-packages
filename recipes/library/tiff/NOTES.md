# library/tiff

- Upstream: https://libtiff.gitlab.io/libtiff/ and
  https://gitlab.com/libtiff/libtiff
- Releases: https://download.osgeo.org/libtiff/
- Source: OSGeo's libtiff download directory, where upstream publishes
  releases.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/tiff.html#tiff

The recipe publishes `library/tiff` (the libraries, headers, manual pages
and docs) and `apps/tiff` (the programs in `/usr/bin`).

## Tests

`ninja test` runs the upstream suite.

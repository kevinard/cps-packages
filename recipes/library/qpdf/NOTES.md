# library/qpdf

- Upstream: https://qpdf.sourceforge.io/ (https://github.com/qpdf/qpdf)
- Releases: https://github.com/qpdf/qpdf/releases
- Source: the GitHub release asset.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/qpdf.html

The recipe publishes two packages: `library/qpdf` (the library, headers
and documentation) and `apps/qpdf` (the command-line tools and their
manual pages).

## Tests

`ctest` runs the full suite.

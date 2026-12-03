# library/libndp

- Upstream: https://libndp.org/ and https://github.com/jpirko/libndp
- Releases: https://github.com/jpirko/libndp/tags
- Source: the BLFS conglomeration on ftp.osuosl.org. libndp.org serves the
  tarball over HTTP only (its HTTPS certificate does not match), and CPS
  requires HTTPS.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/basicnet/libndp.html

## Build

The recipe publishes `library/libndp` (the library and header) and
`system/libndp-tools` (`ndptool` and its man page).

## Tests

None run: the book says the package has no test suite.

# library/ldns

- Upstream: https://www.nlnetlabs.nl/projects/ldns/about/
- Releases: https://www.nlnetlabs.nl/downloads/ldns/
- Source: NLnet Labs' download directory.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/basicnet/ldns.html

## Build

`--with-drill` builds the `drill` query tool, as the book does. The
recipe publishes `library/ldns` (the library, headers, section 3 man
pages) and `apps/ldns` (`drill` and the section 1 man pages).

## Tests

None: `make test` runs `test/test_all.sh` with `tpkg`, but the release
tarball does not include `test/`. The book says ldns has no working
test suite.

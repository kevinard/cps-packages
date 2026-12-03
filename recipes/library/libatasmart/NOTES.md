# library/libatasmart

- Upstream: https://0pointer.de/lennart/projects/libatasmart/
- Releases: https://0pointer.de/public/
- Source: the author's download directory. `0pointer.de` once timed out
  during a build and a BLFS mirror URL was added; it was removed again
  because the failure was transient and the official URL works.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libatasmart.html

## Build

The recipe publishes `library/libatasmart` (the library, headers, Vala
API, documentation) and `system/libatasmart-tools` (`skdump` and
`sktest`).

## Tests

None run: the book says the package has no test suite.

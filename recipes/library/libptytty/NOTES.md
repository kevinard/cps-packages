# library/libptytty

- Upstream: https://software.schmorp.de/pkg/libptytty.html
- Releases: https://dist.schmorp.de/libptytty/
- Source: the author's download server.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libptytty.html

## Build

`PT_UTMP_FILE=/run/utmp` points the utmp support at systemd's location,
as the book does.

## Tests

None run: the book says the package has no test suite.

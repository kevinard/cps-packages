# library/libpcap

- Upstream: https://www.tcpdump.org/
- Releases: https://www.tcpdump.org/release/
- Source: tcpdump.org's release directory.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/basicnet/libpcap.html

Version 1.11.1 comes from the BLFS development book (see
docs/blfs-migration.md); canopa-linux built 1.10.6.

## Build

The build needs `devel/flex` and `devel/bison` for the filter grammar.
As the book does, the script comments out the install of the static
library in the `Makefile`.

## Tests

Upstream has a suite that is not run yet: `make check` builds
`testprogs/` and runs `testprogs/TESTrun` (filter compilation checks,
needs Perl) and `opendeadtest`. The book says the package has no test
suite.

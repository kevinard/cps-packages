# library/lmdb

- Upstream: https://www.symas.com/lmdb, developed in the OpenLDAP
  repository (https://git.openldap.org/openldap/openldap)
- Releases: the `LMDB_*` tags at
  https://git.openldap.org/openldap/openldap/-/tags, and the OpenLDAP
  releases at https://www.openldap.org/software/download/OpenLDAP/openldap-release/
- Source: the OpenLDAP 2.7.2 release tarball, which carries LMDB 1.0.3 in
  `libraries/liblmdb`. The script checks the version macros in `lmdb.h`,
  so a different LMDB in a newer OpenLDAP tarball fails the build. The
  same tarball feeds `library/openldap`.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/server/lmdb.html#lmdb

## Build

- Only `libraries/liblmdb` is built. As the book does, `liblmdb.a` is
  removed from the install target, so no static library is installed.
- Two packages: `library/lmdb` (library and header) and `apps/lmdb` (the
  `mdb_*` tools and their manual pages).

## Tests

`make test` in `libraries/liblmdb` runs `mtest` and `mdb_stat` on a
scratch database. It runs before the `Makefile` edit that drops
`liblmdb.a`, because that edit also removes the library from the test
programs' prerequisites. The book says LMDB has no test suite.

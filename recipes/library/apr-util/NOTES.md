# library/apr-util

- Upstream: https://apr.apache.org/
- Releases: https://archive.apache.org/dist/apr/
- Source: the Apache Software Foundation's release archive.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/apr-util.html#apr-util

## Build

Built with GDBM, OpenSSL crypto, SQLite and unixODBC drivers.
`CPPFLAGS=-DOPENSSL_API_COMPAT=0x30000000L` selects apr-util's OpenSSL 3
code: OpenSSL 4 removed the ENGINE symbols the other branch uses.

## Tests

`make test` runs, then `testall -v` directly with the driver libraries on
`LD_LIBRARY_PATH`.

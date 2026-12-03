# library/apr

- Upstream: https://apr.apache.org/
- Releases: https://archive.apache.org/dist/apr/
- Source: the Apache Software Foundation's release archive.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/apr.html#apr

## Build

As the book does, the build files go to `/usr/share/apr-1/build`
(`--with-installbuilddir`). APR installs `apr-1-config` and its libtool
build files, which run the compiler, so the package requires the
toolchain (`devel/gcc`, `devel/binutils`) at run time.

## Tests

`make test` runs with `-j1`: the test directory compiles some objects
(`testencode.lo`) twice when run in parallel. The toolchain requests
`system/iana-etc` because a test reads `/etc/services`.

## Workarounds

The socket and poll tests use loopback, so the recipe allows
`socket:inet` and `socket:inet6`.

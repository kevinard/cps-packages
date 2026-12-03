# library/curl

- Upstream: https://curl.se/
- Releases: https://curl.se/download/
- Source: curl's download directory.

The header names no book page. The script follows BLFS's curl page as
updated for security advisories SA 13.1-011 and SA 13.1-070, which the
version 8.23.0 fixes (script comment).

## Build

The recipe publishes `library/curl` (`libcurl`, headers, `libcurl.m4`,
section 3 man pages and the documentation) and `apps/curl` (`curl`,
`curl-config` and section 1 man pages). `apps/curl` requires
`system/ca-certificates`, since TLS uses the CA store in
`/etc/ssl/certs` (`--with-ca-path`).

As the book does, the `docs` tree is copied to `/usr/share/doc` without
its build files and man page sources.

## Tests

`make test` runs the upstream suite with `TFLAGS=-j4`.

## Workarounds

The test servers listen on loopback, so the recipe allows `socket:inet`
and `socket:inet6`.

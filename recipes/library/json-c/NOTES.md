# library/json-c

- Upstream: https://github.com/json-c/json-c
- Releases: https://github.com/json-c/json-c/tags
- Source: json-c's own S3 release bucket, which the project links for
  downloads.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/json-c.html#json-c

## Tests

`make test` runs the upstream suite with `USE_VALGRIND=0`. The toolchain
requests `apps/vim` for `xxd`, which a CLI test uses.

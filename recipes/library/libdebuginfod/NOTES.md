# library/libdebuginfod

- Upstream: https://sourceware.org/elfutils/Debuginfod.html
- Releases: https://sourceware.org/ftp/elfutils/
- Source: sourceware.org's elfutils directory, the same tarball as
  `library/libelf`.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/elfutils
  (its `debuginfod` package holds the client and the server)

## Build

A second elfutils build with libcurl and json-c, publishing only the
debuginfod client: `libdebuginfod.so.1`, `debuginfod-find`, the header,
`libdebuginfod.pc`, the client man pages and `/etc/profile.d/debuginfod.sh`.
`library/libelf` is staged and builds with `--enable-libdebuginfod=dummy`,
which compiles libdwfl's `dlopen("libdebuginfod.so.1")` without linking
libcurl into the bootstrap; installing this package turns it on for libdw
users (`eu-stack`, `eu-addr2line`, systemd-coredump).

The server (`--enable-debuginfod`, needing libmicrohttpd, sqlite and
libarchive) stays off: `cps repo debuginfod` writes a static tree from a
published repository instead (#36).

No `*.urls` file ships, so `DEBUGINFOD_URLS` stays unset until Canopa
hosts a server. `devel/binutils` keeps `--without-debuginfod`: it is in the
compiler loop, and libcurl's closure would join it.

Keep the version equal to `library/libelf`'s upstream version.

## Patches

- `0001-skip-live-ptrace-tests.patch`: `library/libelf`'s patch, skipping
  the four live ptrace tests the sandbox denies; see its NOTES.

## Tests

`make check` runs the whole elfutils suite against libdw with the real
client present. The debuginfod tests need the server and skip.

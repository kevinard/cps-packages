# library/slang

- Upstream: https://www.jedsoft.org/slang/
- Releases: https://www.jedsoft.org/releases/slang/
- Source: the author's release directory.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/slang.html#slang

The recipe publishes `library/slang` (libslang, headers, the `slsh`
library files and modules, docs) and `devel/slang` (`slsh`, its manual
page and `/etc/slsh.rc`).

## Build

`--with-readline=gnu` makes `slsh` use GNU Readline, and `RPATH=` on
`make` and `make install` builds the binaries without an rpath, as the
book does.

## Tests

`make check` runs with `LC_ALL=C`; the reason for the locale is not
recorded.

## Workarounds

The socket module's test opens an IPv4 socket, so the sandbox allows
`socket:inet`. Without it the suite fails.

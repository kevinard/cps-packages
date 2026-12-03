# library/nettle

- Upstream: https://www.lysator.liu.se/~nisse/nettle/
- Releases: https://ftp.gnu.org/gnu/nettle/
- Source: `ftpmirror.gnu.org`, GNU's mirror redirector.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/postlfs/nettle.html

## Build

- No static libraries. As the book does, the shared libraries are made
  executable (`chmod 755`) and the HTML and PDF manuals are installed.
- Two packages: `library/nettle` (`libnettle`, `libhogweed`, headers,
  documentation) and `apps/nettle` (`nettle-hash`, `pkcs1-conv` and the
  other tools).

## Tests

`make check` runs upstream's suite.

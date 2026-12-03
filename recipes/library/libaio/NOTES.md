# library/libaio

- Upstream: https://pagure.io/libaio
- Releases: https://releases.pagure.org/libaio/
- Source: Pagure's release host.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libaio.html

## Build

As the book does, the script comments out the install of the static
library in `src/Makefile`.

## Tests

`make partcheck` runs, the book's test target.

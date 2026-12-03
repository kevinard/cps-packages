# library/sg3-utils

- Upstream: https://sg.danny.cz/sg/sg3_utils.html
- Releases: https://sg.danny.cz/sg/p/
- Source: the author's download directory.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/sg3_utils.html#sg3_utils

The recipe publishes `library/sg3-utils` (libsgutils2 and its headers)
and `system/sg3-utils` (the tools).

## Build

The script runs `autoreconf -fiv` before `configure`; the reason is not
recorded.

## Tests

None: the book states there is no upstream suite. `ttesting/` holds
standalone programs, most of which need a SCSI device; the build does
not use them.

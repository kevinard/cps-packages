# devel/book-maintenance-config

- Upstream: https://www.linuxfromscratch.org/blfs/
- Releases: https://www.linuxfromscratch.org/blfs/downloads/
- Source: the BLFS project's HTML book tarball.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/introduction/la-files.html

## Build

Not upstream software: the package carries the book's library
maintenance guidance. The script extracts the `remove-la-files.sh`
helper from the book's `la-files.html`, checks its SHA-256, and installs
it in `/usr/sbin`. It also installs the book's `la-files.html`,
`libraries.html` and `position.html` pages as documentation and
`mit.html` as the license.

## Tests

None: the package has no test suite.

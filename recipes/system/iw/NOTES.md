# system/iw

- Upstream: https://wireless.docs.kernel.org/en/latest/en/users/documentation/iw.html
- Releases: https://www.kernel.org/pub/software/network/iw/
- Source: kernel.org's iw directory.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/basicnet/iw.html#iw

## Build

As the book does, a `sed` makes the Makefile install the manual page
uncompressed.

## Tests

None: the book states there is no upstream suite. The Makefile's `check`
target only rebuilds under the sparse static analyzer.

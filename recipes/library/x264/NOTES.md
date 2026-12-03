# library/x264

- Upstream: https://www.videolan.org/developers/x264.html and
  https://code.videolan.org/videolan/x264
- Releases: https://anduin.linuxfromscratch.org/BLFS/x264/ for BLFS's
  snapshots; upstream releases only from git
  (https://code.videolan.org/videolan/x264).
- Source: anduin.linuxfromscratch.org. The tarball is a snapshot BLFS
  makes itself; x264 publishes no release tarballs.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/multimedia/x264.html#x264

## Build

`--enable-shared --disable-cli` builds only the shared library, without
the `x264` command-line encoder, as the book does.

## Tests

The book gives no test target. The script runs upstream's
`make checkasm` and the `checkasm8` and `checkasm10` it builds, which
check every assembly routine the build machine's CPU supports against
the C version, at 8 and 10 bits. Routines for instruction sets the CPU
lacks are not checked. Nothing is skipped.

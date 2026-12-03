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

None run: the book gives no upstream test target. canopa-linux checked
the installed API by hand; those checks are not part of this recipe.

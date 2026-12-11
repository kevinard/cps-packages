# library/libavif

- Upstream: https://github.com/AOMediaCodec/libavif
- Releases: https://github.com/AOMediaCodec/libavif/releases
- Source: GitHub's archive of the `v1.4.2` tag, and GitHub's archive of
  the libargparse commit `cmake/Modules/LocalLibargparse.cmake` names,
  unpacked into `ext/libargparse` for the apps, as Arch does.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libavif

## Build

Codecs as Arch: aom, dav1d, rav1e and SVT-AV1 from the system, with
libsharpyuv (libwebp) and libxml2. Differences:

- `AVIF_LIBYUV=OFF`: libyuv only speeds up RGB/YUV conversion, and
  libavif has its own; the tree does not package libyuv.
- no man pages: they need pandoc.
- no gdk-pixbuf loader, as Arch.

The recipe publishes `library/libavif` and `apps/libavif-tools`
(`avifenc`, `avifdec`, `avifgainmaputil`).

## Tests

`ctest` with `AVIF_BUILD_TESTS=ON` and the tree's googletest
(`devel/googletest`). Arch runs none.

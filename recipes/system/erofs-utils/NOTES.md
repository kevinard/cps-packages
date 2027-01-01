# system/erofs-utils

- Upstream: https://git.kernel.org/pub/scm/linux/kernel/git/xiang/erofs-utils.git
- Releases: the repository's tags
- Source: kernel.org's snapshot of the release tag; upstream publishes no
  other tarball.
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/erofs-utils

canopa zones seals its images with `mkfs.erofs`, and `canopa-tools iso`
uses it too (#119).

## Build

- On: multithreading and every compressor the kernel reads (LZ4, LZMA,
  DEFLATE, Zstandard).
- DEFLATE uses the built-in encoder and zlib. libdeflate, which Arch adds,
  is only in cps-packages-extra, and only decompresses faster here.
- Off: `erofsfuse`, as the kernel mounts EROFS, and the sources that read
  from S3, OCI registries and NBD, which would bring in libcurl, OpenSSL,
  libxml2, json-c and libnl.

## Tests

The release has no test suite. The script packs erofs-utils' own `lib/`
with each compressor, twice, and checks that both images are identical,
that `fsck.erofs` accepts them, and that what it extracts equals the
original.

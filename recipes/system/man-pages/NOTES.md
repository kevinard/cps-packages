# system/man-pages

- Upstream: https://www.kernel.org/doc/man-pages/
- Releases: https://www.kernel.org/pub/linux/docs/man-pages/
- Source: kernel.org's man-pages directory, through cdn.kernel.org.
- Book: LFS 13.1-systemd, section 8.3 (Man-pages). The version follows
  the LFS development book (r13.1-42-systemd); see
  `docs/lfs-migration.md`.

## Build

As the book does, the `crypt*` pages in `man3` are removed, because
libxcrypt installs better ones, and `make install` runs with `-R GIT=false`.

## Tests

None: the package is documentation.

# library/xz

- Upstream: https://tukaani.org/xz/ and https://github.com/tukaani-project/xz
- Releases: https://github.com/tukaani-project/xz/releases
- Source: the `xz-5.8.4.tar.xz` asset of the GitHub release.
- Book: LFS 13.1-systemd, section 8.8 (Xz)

The recipe publishes `library/xz` (liblzma, headers, docs and manual
pages) and `system/xz` (the tools).

## Build

Xz is part of the compiler loop (`build/base`'s runtime closure), so it
requests `build/base` with `bootstrap=#true`; see `docs/bootstrap.md`.
The version is 5.8.4, newer than the book's, for the LFS advisory fixes
recorded in `docs/lfs-migration.md`.

## Tests

`make check` runs the upstream suite.

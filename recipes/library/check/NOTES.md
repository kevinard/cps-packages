# library/check

- Upstream: https://libcheck.github.io/check/ (repository: https://github.com/libcheck/check)
- Releases: https://github.com/libcheck/check/releases
- Source: the project's GitHub release asset.
- Book: https://www.linuxfromscratch.org/lfs/view/12.2-systemd/chapter08/check.html

The header points at LFS 12.2's page, the last LFS book with Check.

## Build

The recipe publishes `library/check` (the library, headers, `check.m4`,
info manual and docs) and `devel/check` (`checkmk` and the man pages).

Configured with `-std=gnu17`: this release targets pre-C23 C, and GCC
defaults to C23.

## Tests

`make check` runs the upstream suite.

# devel/libtool

- Upstream: https://www.gnu.org/software/libtool/
- Releases: https://ftp.gnu.org/gnu/libtool/
- Source: ftp.gnu.org.
- Book: LFS 13.1-systemd, section 8.40 (`docs/lfs-packages.tsv`)

## Build

The recipe publishes `library/libltdl` (`libltdl`, its headers, and the
`libtool` data under `/usr/share`) and `devel/libtool` (`libtool` and
`libtoolize`). As LFS does, the static `libltdl.a` is removed.

## Tests

The upstream Autotest suite runs with the build's job count in
`TESTSUITEFLAGS`, and prints `tests/testsuite.log` when it fails.

## Workarounds

The suite installs its own fixtures under `tests/testsuite.dir`, so it
runs with `env -u DESTDIR`; otherwise CPS's exported `DESTDIR` would
redirect those installs.

# devel/autoconf

- Upstream: https://www.gnu.org/software/autoconf/
- Releases: https://ftp.gnu.org/gnu/autoconf/
- Source: GNU's FTP server.
- Book: LFS 13.1-systemd, section 8.47 (`docs/lfs-packages.tsv`)

## Tests

`make check` runs the upstream suite, with the worker's job count passed
to Autotest (`TESTSUITEFLAGS=-j$CPS_BUILD_JOBS`).

# devel/dejagnu

- Upstream: https://www.gnu.org/software/dejagnu/
- Releases: https://ftp.gnu.org/gnu/dejagnu/
- Source: ftp.gnu.org.
- Book: LFS 13.1-systemd, section 8.19 (`docs/lfs-packages.tsv`)

## Tests

`make check VERBOSE=yes` runs the upstream suite with the tree's Expect,
which DejaGnu also needs at run time.

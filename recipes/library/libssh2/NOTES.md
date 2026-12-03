# library/libssh2

- Upstream: https://www.libssh2.org/ and https://github.com/libssh2/libssh2
- Releases: https://www.libssh2.org/download/
- Source: libssh2.org's download directory.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/libssh2.html

## Patches

- `0001-libssh2-1-11-1-security-fixes-1.patch`: BLFS's backport of
  upstream commits `2dae3024`, `17626857` and `97acf3df` to 1.11.1,
  fixing CVE-2026-55200 (remote code execution, exploited in the wild),
  CVE-2025-15661 and CVE-2026-55199 in `packet.c`, `sftp.c` and
  `transport.c`. Applied upstream; drop it when moving to a release that
  contains those commits.

## Tests

`make check` runs with `--disable-docker-tests`, since the tests against
an OpenSSH server run in Docker. The script sets `USER=root` and
`LOGNAME=root` for the suite; the reason is not recorded.

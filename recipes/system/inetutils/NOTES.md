# system/inetutils

- Upstream: https://www.gnu.org/software/inetutils/
- Releases: https://ftp.gnu.org/gnu/inetutils/
- Source: ftp.gnu.org.
- Book: LFS 13.1-systemd, section 8.44 (Inetutils)

## Patches

- `0001-offline-worker-tests.patch`: `tests/ifconfig.sh`,
  `tests/ping-localhost.sh` and `tests/traceroute-localhost.sh` exit 77
  (skip) unless `CPS_BUILD_FULL_TESTS` is `1`. They need Internet-family
  sockets or interface enumeration, which the sandbox denies. Local, not
  submitted upstream.

## Build

The `sed` in `telnet/telnet.c` and most `--disable-*` options follow the
book. Beyond it:

- `--disable-hostname`: `system/coreutils` installs `hostname`.
- `--disable-traceroute`: `system/traceroute` (BLFS) provides
  `traceroute`, as in canopa-linux's LFS continuation, so both packages
  install together. The script checks that no `traceroute` was installed.
  See `docs/blfs-migration.md`.

The toolchain requests `system/iana-etc` for `/etc/services`
and `/etc/protocols`.

## Tests

`make check` runs the offline suite. Unless the `FULL_TESTS` option is
`1`, the interface and ping tests report skips (see Patches).

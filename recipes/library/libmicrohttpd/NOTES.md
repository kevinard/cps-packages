# library/libmicrohttpd

- Upstream: https://www.gnu.org/software/libmicrohttpd/
- Releases: https://ftp.gnu.org/gnu/libmicrohttpd/
- Source: ftp.gnu.org, with GNU's mirror redirector as the fallback. The
  1.0.11 tarball was checked against its signature (Christian Grothoff,
  `D8423BCB326C7907033929C7939E6BE1E29FC3CC`, in GNU's keyring).
- Arch: https://gitlab.archlinux.org/archlinux/packaging/packages/libmicrohttpd

`system/systemd-journal-remote` is its only user (#68): the journal
collector and gateway serve HTTP with it. systemd loads it with `dlopen()`.

## Patches

- `0001-mhd-version-1.0.11.patch`: the 1.0.11 tarball's header still says
  1.0.10 in `MHD_VERSION`, which upstream's own `test_mhd_version` catches.
  Drop it with the next release.

## Build

`--enable-https` fails the build if GnuTLS is missing, instead of leaving
HTTPS out. The example programs and the testing tools are not built.

## Tests

`make check` runs. The tests that make HTTP requests use libcurl and serve
on loopback, so the sandbox allows `socket:inet` and `socket:inet6`.

## License

With HTTPS support, only the LGPL applies; the eCos option in `COPYING` is
for builds without it. The Info manual is under the GFDL.

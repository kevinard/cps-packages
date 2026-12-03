# apps/pax

- Upstream: MirOS paxmirabilis; www.mirbsd.org no longer resolves
- Releases: none reachable upstream; BLFS's copy is in
  https://ftp.osuosl.org/pub/blfs/conglomeration/pax/
- Source: the BLFS conglomeration directory on ftp.osuosl.org, because
  MirBSD's www.mirbsd.org no longer resolves.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/pax.html

## Build

`Build.sh` builds the program; the script installs `pax` and `pax.1` by
hand. The recipe ships `pax-20240817-upstream-license-notices.txt`, the
license notices extracted from the source files, as its license text.

## Tests

None: the package has no test suite.

## License

From the extracted notices: BSD-3-Clause for the BSD-derived pax code,
MirOS for mirabilos's files (`Build.sh`, `ar.c`, `compat.*`,
`strlfun.inc`), and ISC for `reallocarray.c`, `strtonum.c` and the
strlcpy part of `strlfun.inc`.

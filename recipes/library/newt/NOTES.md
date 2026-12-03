# library/newt

- Upstream: https://pagure.io/newt
- Releases: https://pagure.io/newt (tags)
- Source: BLFS's conglomeration directory on `ftp.osuosl.org`.
  `releases.pagure.org/newt` no longer has the tarball.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/newt.html#newt

## Build

- As the book does, `Makefile.in` is edited so the static library is
  neither built nor installed.
- Built with GPM support and the Python `snack` bindings, for the
  toolchain's Python version (`--with-python=pythonX.Y`, computed from
  `python3`). `library/newt` requires `library/python` for the bindings.
- Two packages: `library/newt` (library, headers, Python bindings,
  translations) and `apps/newt` (`whiptail` and its manual page).

## Tests

None: newt has no test suite.

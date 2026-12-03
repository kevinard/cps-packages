# apps/compface

- Upstream: none maintained; the last release was published on the
  XEmacs FTP site
- Releases: none expected
- Source: anduin.linuxfromscratch.org, BLFS's copy. compface is
  unmaintained, and the XEmacs FTP copy has an invalid HTTPS certificate.
- Book: https://www.linuxfromscratch.org/blfs/view/13.1-systemd/general/compface.html

## Build

The `autoreconf` and the `sed` that adds `#include <unistd.h>` to
`cmain.c` and `uncmain.c` are canopa-linux's recorded commands. The
makefile has no `DESTDIR`, so the install overrides `BINDIR`, `LIBDIR`,
`MANDIR` and `INCLUDEDIR` instead. The script also installs
`xbm2xface.pl`.

The recipe ships `compface-1.5.2-upstream-license-notices.txt`, the
license notices extracted from the source files, as its license text.

## Tests

None: the package has no test suite.

## License

James Ashton's notice ("permission is given to distribute these sources,
as long as the copyright messages are not removed, and no monies are
exchanged") has no SPDX identifier, so the package keeps
`LicenseRef-Compface`, as Fedora does. The license file the recipe ships
holds the notices.
